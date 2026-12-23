package atest

import (
	"context"
	"testing"

	"github.com/google/uuid"
)

func TestConfirmBookingReturnsZeroForMissingBooking(t *testing.T) {
	queries := newQueries(t)
	count, err := queries.ConfirmBooking(context.Background(), uuid.New())
	if err != nil {
		t.Fatalf("ConfirmBooking returned error: %v", err)
	}
	if count != 0 {
		t.Fatalf("ConfirmBooking affected %d rows, want 0", count)
	}
}
