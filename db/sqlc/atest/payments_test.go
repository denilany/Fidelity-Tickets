package atest

import (
	"context"
	"database/sql"
	"errors"
	"testing"

	db "github.com/denilany/Fidelity-Tickets/db/sqlc"
	"github.com/google/uuid"
)

func TestUpdatePaymentAttemptStatusReturnsNoRowsForMissingAttempt(t *testing.T) {
	queries := newQueries(t)
	_, err := queries.UpdatePaymentAttemptStatus(context.Background(), db.UpdatePaymentAttemptStatusParams{
		Status: db.PaymentStatusSucceeded, ProviderPaymentID: sql.NullString{Valid: false}, ID: uuid.New(),
	})
	if !errors.Is(err, sql.ErrNoRows) {
		t.Fatalf("UpdatePaymentAttemptStatus error = %v, want sql.ErrNoRows", err)
	}
}
