package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"

	"github.com/google/uuid"
)

func TestGetEventByIDReturnsNoRowsForMissingEvent(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.GetEventByID(context.Background(), uuid.New())
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("GetEventByID error = %v, want sql.ErrNoRows", err)
	}
}
