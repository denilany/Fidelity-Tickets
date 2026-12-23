package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"

	"github.com/google/uuid"
)

func TestGetVenueByIDReturnsNoRowsForMissingVenue(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.GetVenueByID(context.Background(), uuid.New())
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("GetVenueByID error = %v, want sql.ErrNoRows", err)
	}
}
