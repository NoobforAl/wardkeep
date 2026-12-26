package control

import (
	"testing"

	"github.com/NoobforAl/wardkeep/internal/testport"
)

func freePort(t *testing.T) int {
	t.Helper()
	return testport.Free(t)
}
