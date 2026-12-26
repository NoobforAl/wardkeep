package usage

import (
	"os"
	"path/filepath"
	"testing"
	"time"
)

type clock struct{ t time.Time }

func (c *clock) now() time.Time { return c.t }

func open(t *testing.T, path string, c *clock) *Ledger {
	t.Helper()
	l, err := Open(path, c.now)
	if err != nil {
		t.Fatal(err)
	}
	return l
}

func TestCountsPerDayAndMonthAndSurvivesARestart(t *testing.T) {
	path := filepath.Join(t.TempDir(), "sub", "usage.json")
	c := &clock{time.Date(2026, 1, 31, 23, 59, 0, 0, time.FixedZone("", 3*3600+1800))}
	l := open(t, path, c)
	must(t, l.Add("a", Amount{10, 100}))
	c.t = c.t.Add(-24 * time.Hour)
	must(t, l.Add("a", Amount{1, 2}))
	c.t = c.t.Add(24 * time.Hour)
	if n := l.Now("a"); n.Today != (Amount{10, 100}) || n.Month != (Amount{11, 102}) || n.Total != (Amount{11, 102}) {
		t.Fatalf("in January: %+v", n)
	}
	must(t, l.Flush())

	c.t = c.t.Add(2 * time.Minute) // the device's midnight, not UTC's: a new day and a new month
	l = open(t, path, c)
	if n := l.Now("a"); n.Date != "2026-02-01" || n.Today != (Amount{}) || n.Month != (Amount{}) || n.Total != (Amount{11, 102}) {
		t.Fatalf("in February: %+v", n)
	}
	if n := l.Now("b"); n.Total != (Amount{}) {
		t.Fatalf("another server: %+v", n)
	}

	c.t = c.t.AddDate(0, 0, keepDays+1)
	must(t, l.Add("a", Amount{5, 5}))
	if days := l.Report().Servers["a"].Days; len(days) != 1 {
		t.Fatalf("old days are kept: %v", days)
	}
	must(t, l.Reset("a"))
	if n := open(t, path, c).Now("a"); n.Total != (Amount{}) {
		t.Fatalf("after a reset: %+v", n)
	}
}

func TestBlocked(t *testing.T) {
	c := &clock{time.Date(2026, 3, 10, 12, 0, 0, 0, time.UTC)}
	path := filepath.Join(t.TempDir(), "usage.json")
	l := open(t, path, c)
	must(t, l.SetLimits(map[string]Limit{
		"day":   {Bytes: 100, Period: Day, Action: Stop},
		"month": {Bytes: 100, Period: Month, Action: Stop},
		"warn":  {Bytes: 100, Period: Day, Action: Warn},
	}))
	check := func(when string, want ...bool) {
		t.Helper()
		for i, id := range []string{"day", "month", "warn", "none"} {
			if got := l.Blocked(id); got != want[i] {
				t.Errorf("%s: %s is blocked = %v, want %v", when, id, got, want[i])
			}
		}
	}
	add := func(n int64) {
		for _, id := range []string{"day", "month", "warn", "none"} {
			must(t, l.Add(id, Amount{Down: n}))
		}
	}
	add(99)
	check("just below", false, false, false, false)
	add(1)
	check("reached", true, true, false, false)
	l = open(t, path, c)
	c.t = c.t.AddDate(0, 0, 1)
	must(t, l.Add("month", Amount{Up: 100}))
	check("the next day, after a restart", false, true, false, false)
	must(t, l.SetLimits(map[string]Limit{"month": {Bytes: 100, Period: Month, Action: Stop, PausedUntil: c.t.Add(time.Hour)}}))
	check("paused", false, false, false, false)
	c.t = c.t.Add(time.Hour)
	check("the pause is over", false, true, false, false)
	c.t = c.t.AddDate(0, 1, 0)
	check("the next month", false, false, false, false)
}

func TestRefusesBadLimitsAndABrokenFile(t *testing.T) {
	path := filepath.Join(t.TempDir(), "usage.json")
	l := open(t, path, &clock{time.Now()})
	for _, bad := range []Limit{{}, {Bytes: -1, Period: Day, Action: Stop}, {Bytes: 1, Period: "week", Action: Stop}, {Bytes: 1, Period: Day}} {
		if l.SetLimits(map[string]Limit{"a": bad}) == nil {
			t.Errorf("accepted %+v", bad)
		}
	}
	must(t, os.WriteFile(path, []byte(`{"servers":{"a":nul`), 0o600))
	l, err := Open(path, nil)
	if err == nil {
		t.Error("a broken file is not reported")
	}
	must(t, l.Add("a", Amount{1, 1})) // and still counts
	must(t, os.WriteFile(path, []byte(`{"servers":{"a":null},"limits":{"a":{"bytes":0}}}`), 0o600))
	l = open(t, path, &clock{time.Now()})
	must(t, l.Add("a", Amount{1, 1}))
	if l.Blocked("a") {
		t.Error("a zero limit blocks")
	}
}

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}
