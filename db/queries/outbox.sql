-- name: CreateOutboxEvent :one
INSERT INTO outbox_events (
  id,
  aggregate_type,
  aggregate_id,
  event_type,
  payload,
  created_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(aggregate_type),
  sqlc.arg(aggregate_id),
  sqlc.arg(event_type),
  sqlc.arg(payload)::jsonb,
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: ListPendingOutboxEvents :many
SELECT *
FROM outbox_events
WHERE published_at IS NULL
ORDER BY created_at, id
LIMIT sqlc.arg(page_size)::int
FOR UPDATE SKIP LOCKED;

-- name: MarkOutboxEventPublished :execrows
UPDATE outbox_events
SET
  published_at = CURRENT_TIMESTAMP,
  attempts = attempts + 1
WHERE id = sqlc.arg(id)
  AND published_at IS NULL;

-- name: IncrementOutboxEventAttempts :execrows
UPDATE outbox_events
SET attempts = attempts + 1
WHERE id = sqlc.arg(id)
  AND published_at IS NULL;
