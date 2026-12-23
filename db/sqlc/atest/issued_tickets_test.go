package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"
)

func TestCheckInIssuedTicketReturnsNoRowsForUnknownCode(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.CheckInIssuedTicket(context.Background(), "unknown-ticket-code-hash")
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("CheckInIssuedTicket error = %v, want sql.ErrNoRows", err)
	}
}
