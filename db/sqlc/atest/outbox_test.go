package atest

import (
	"context"
	"testing"

	"github.com/google/uuid"
)

func TestMarkOutboxEventPublishedReturnsZeroForMissingEvent(t *testing.T) {
	queries := newQueries(t)
	count, err := queries.MarkOutboxEventPublished(context.Background(), uuid.New())
	if err != nil {
		t.Fatalf("MarkOutboxEventPublished returned error: %v", err)
	}
	if count != 0 {
		t.Fatalf("MarkOutboxEventPublished affected %d rows, want 0", count)
	}
}
