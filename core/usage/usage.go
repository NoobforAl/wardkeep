// Package usage counts the data that went through each server, day by day, and knows the limits the user set on
// it. The core keeps the count, not the app: on Android the VPN goes on after the app is swiped away and starts
// without it (always-on), and a limit has to hold then too.
//
// The file holds profile IDs, dates and byte counts, and nothing about where the traffic went.
package usage

import (
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"os"
	"path/filepath"
	"sync"
	"time"
)

// Period is the time a limit counts over: a calendar day or a calendar month of the device.
type Period string

const (
	Day   Period = "day"
	Month Period = "month"
)

// Action is what happens when a limit is reached.
type Action string

const (
	// Stop ends the use of the server: another one takes over, or the VPN disconnects.
	Stop Action = "stop"
	// Warn only shows it in the app.
	Warn Action = "warn"
)

// Limit is how much data the user allows through one server in a period.
type Limit struct {
	Bytes  int64  `json:"bytes"`
	Period Period `json:"period"`
	Action Action `json:"action"`
	// PausedUntil lifts the limit until then ("connect anyway").
	PausedUntil time.Time `json:"paused_until,omitzero"`
}

// Validate says what is wrong with a limit from outside.
func (l Limit) Validate() error {
	switch {
	case l.Bytes <= 0:
		return errors.New("a data limit must be more than 0 bytes")
	case l.Period != Day && l.Period != Month:
		return fmt.Errorf("unknown limit period %q", l.Period)
	case l.Action != Stop && l.Action != Warn:
		return fmt.Errorf("unknown limit action %q", l.Action)
	}
	return nil
}

// Amount is data sent and received, in bytes.
type Amount struct {
	Up   int64 `json:"up"`
	Down int64 `json:"down"`
}

// Total is both directions together, which is what a limit (and a provider's quota) counts.
func (a Amount) Total() int64 { return a.Up + a.Down }

func (a Amount) plus(b Amount) Amount { return Amount{a.Up + b.Up, a.Down + b.Down} }

// Server is what one server has carried.
type Server struct {
	Since time.Time `json:"since,omitzero"`
	Total Amount    `json:"total"`
	// Days maps a date (2006-01-02, the device's calendar) to that day's data.
	Days map[string]Amount `json:"days,omitempty"`
}

// Now is the current use of one server, sent with the engine's state.
type Now struct {
	ID    string `json:"id"`
	Date  string `json:"date"`
	Today Amount `json:"today"`
	Month Amount `json:"month"`
	Total Amount `json:"total"`
}

// Report is everything counted, for the app's charts.
type Report struct {
	Date    string            `json:"date"`
	Servers map[string]Server `json:"servers"`
}

const (
	dateFormat = "2006-01-02"
	// keepDays covers this month and the whole one before it.
	keepDays  = 62
	saveEvery = 15 * time.Second
)

// Ledger is the saved count. It is safe for concurrent use.
type Ledger struct {
	mu   sync.Mutex
	path string
	now  func() time.Time
	data file
	// dirty is set while memory holds something the file does not.
	dirty bool
	saved time.Time
}

type file struct {
	Servers map[string]*Server `json:"servers"`
	Limits  map[string]Limit   `json:"limits,omitempty"`
}

// Open reads the ledger at path; a missing file is an empty ledger. An unreadable one is reported and also
// replaced by an empty one: losing the count must not keep the user from connecting. now is the device's clock
// in its own time zone (nil: time.Now).
func Open(path string, now func() time.Time) (*Ledger, error) {
	if now == nil {
		now = time.Now
	}
	l := &Ledger{path: path, now: now}
	raw, err := os.ReadFile(path) //nolint:gosec // G304: the core's own data directory
	// Windows refuses a file another program (a virus scanner) has open for a moment: that must not cost the count.
	for try := 0; err != nil && !errors.Is(err, os.ErrNotExist) && try < 10; try++ {
		time.Sleep(50 * time.Millisecond)
		raw, err = os.ReadFile(path) //nolint:gosec // G304: as above
	}
	switch {
	case errors.Is(err, os.ErrNotExist):
		err = nil
	case err == nil:
		err = json.Unmarshal(raw, &l.data)
	}
	if err != nil {
		l.data = file{}
	}
	if l.data.Servers == nil {
		l.data.Servers = map[string]*Server{}
	}
	maps.DeleteFunc(l.data.Servers, func(_ string, s *Server) bool { return s == nil })
	maps.DeleteFunc(l.data.Limits, func(_ string, lim Limit) bool { return lim.Validate() != nil })
	return l, err
}

// Add counts data for a server, and saves now and then.
func (l *Ledger) Add(id string, a Amount) error {
	if a == (Amount{}) {
		return nil
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	now := l.now()
	s := l.data.Servers[id]
	if s == nil {
		s = &Server{Since: now}
		l.data.Servers[id] = s
	}
	if s.Days == nil {
		s.Days = map[string]Amount{}
	}
	today := now.Format(dateFormat)
	if _, ok := s.Days[today]; !ok {
		oldest := now.AddDate(0, 0, -keepDays).Format(dateFormat)
		maps.DeleteFunc(s.Days, func(day string, _ Amount) bool { return day < oldest })
	}
	s.Days[today] = s.Days[today].plus(a)
	s.Total = s.Total.plus(a)
	l.dirty = true
	if time.Since(l.saved) < saveEvery {
		return nil
	}
	return l.saveLocked()
}

// Now returns the current use of a server.
func (l *Ledger) Now(id string) Now {
	l.mu.Lock()
	defer l.mu.Unlock()
	return l.nowLocked(id)
}

func (l *Ledger) nowLocked(id string) Now {
	today := l.now().Format(dateFormat)
	n := Now{ID: id, Date: today}
	s := l.data.Servers[id]
	if s == nil {
		return n
	}
	n.Today, n.Total = s.Days[today], s.Total
	month := today[:len("2006-01")]
	for day, a := range s.Days {
		if len(day) >= len(month) && day[:len(month)] == month {
			n.Month = n.Month.plus(a)
		}
	}
	return n
}

// Report returns everything counted.
func (l *Ledger) Report() Report {
	l.mu.Lock()
	defer l.mu.Unlock()
	r := Report{Date: l.now().Format(dateFormat), Servers: make(map[string]Server, len(l.data.Servers))}
	for id, s := range l.data.Servers {
		c := *s
		c.Days = maps.Clone(s.Days)
		r.Servers[id] = c
	}
	return r
}

// Reset forgets what the servers have carried. Their limits stay.
func (l *Ledger) Reset(ids ...string) error {
	l.mu.Lock()
	defer l.mu.Unlock()
	for _, id := range ids {
		delete(l.data.Servers, id)
	}
	l.dirty = true
	return l.saveLocked()
}

// SetLimits replaces all limits.
func (l *Ledger) SetLimits(limits map[string]Limit) error {
	for _, lim := range limits {
		if err := lim.Validate(); err != nil {
			return err
		}
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	if maps.EqualFunc(l.data.Limits, limits, func(a, b Limit) bool {
		return a.Bytes == b.Bytes && a.Period == b.Period && a.Action == b.Action && a.PausedUntil.Equal(b.PausedUntil)
	}) {
		return nil
	}
	l.data.Limits = maps.Clone(limits)
	l.dirty = true
	return l.saveLocked()
}

// Blocked says whether a server has used up a limit that ends its use.
func (l *Ledger) Blocked(id string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	lim, ok := l.data.Limits[id]
	if !ok || lim.Action != Stop || l.now().Before(lim.PausedUntil) {
		return false
	}
	n := l.nowLocked(id)
	if lim.Period == Day {
		return n.Today.Total() >= lim.Bytes
	}
	return n.Month.Total() >= lim.Bytes
}

// Flush writes what is not saved yet.
func (l *Ledger) Flush() error {
	l.mu.Lock()
	defer l.mu.Unlock()
	return l.saveLocked()
}

func (l *Ledger) saveLocked() error {
	if !l.dirty {
		return nil
	}
	// A failed write is tried again after saveEvery, not every second.
	l.saved = time.Now()
	raw, err := json.Marshal(l.data)
	if err != nil {
		return err
	}
	if err := os.MkdirAll(filepath.Dir(l.path), 0o700); err != nil {
		return err
	}
	tmp := l.path + ".tmp"
	if err := os.WriteFile(tmp, raw, 0o600); err != nil {
		return err
	}
	if err := os.Rename(tmp, l.path); err != nil {
		return err
	}
	l.dirty = false
	return nil
}
