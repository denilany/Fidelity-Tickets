package atest

import (
	"context"
	"testing"

	db "github.com/denilany/Fidelity-Tickets/db/sqlc"
)

func TestMarkWebhookEventProcessedReturnsZeroForMissingEvent(t *testing.T) {
	queries := newQueries(t)
	count, err := queries.MarkWebhookEventProcessed(context.Background(), db.MarkWebhookEventProcessedParams{
		Provider: "stripe", ProviderEventID: "missing-event",
	})
	if err != nil {
		t.Fatalf("MarkWebhookEventProcessed returned error: %v", err)
	}
	if count != 0 {
		t.Fatalf("MarkWebhookEventProcessed affected %d rows, want 0", count)
	}
}
