package atest

import (
	"context"
	"testing"
)

func TestExpireBookingsAndReleaseHoldsAgainstPostgres(t *testing.T) {
	queries := newQueries(t)
	if err := queries.ExpireBookingsAndReleaseHolds(context.Background()); err != nil {
		t.Fatalf("ExpireBookingsAndReleaseHolds returned error: %v", err)
	}
}
