package engine

import "testing"

// The server after the one over its limit does not answer either: the user is told of the limit, not that the
// first server failed.
func TestLimitIsStillTheReasonAfterMoreHops(t *testing.T) {
	e := New(Config{DataDir: t.TempDir()})
	e.mu.Lock()
	defer e.mu.Unlock()
	e.carryFailover = &FailoverEvent{From: "one", To: "two", Reason: msgDataLimit, Code: ErrDataLimit}
	e.setState(State{Status: StatusRunning, Selected: "three", Failover: &FailoverEvent{From: "two", To: "three", Reason: "timeout"}})
	if f := e.state.Failover; f.From != "one" || f.To != "three" || f.Code != ErrDataLimit || f.Reason != msgDataLimit {
		t.Fatalf("failover = %+v", f)
	}
}
