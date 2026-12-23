package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"

	db "github.com/denilany/Fidelity-Tickets/db/sqlc"
	"github.com/google/uuid"
)

func TestUpdatePerformerInfoReturnsNoRowsForMissingPerformer(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.UpdatePerformerInfo(context.Background(), db.UpdatePerformerInfoParams{
		Name:        sql.NullString{String: "Updated performer", Valid: true},
		Description: sql.NullString{Valid: false},
		ID:          uuid.New(),
	})
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("UpdatePerformerInfo error = %v, want sql.ErrNoRows", err)
	}
}
