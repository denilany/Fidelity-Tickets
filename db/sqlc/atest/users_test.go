package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"
)

func TestGetUserByEmailReturnsNoRowsForMissingUser(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.GetUserByEmail(context.Background(), "missing-user@example.test")
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("GetUserByEmail error = %v, want sql.ErrNoRows", err)
	}
}
