-- name: RecordWebhookEvent :execrows
INSERT INTO webhook_events (
  id,
  provider,
  provider_event_id,
  event_type,
  status,
  payload,
  received_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(provider),
  sqlc.arg(provider_event_id),
  sqlc.arg(event_type),
  'received',
  sqlc.arg(payload)::jsonb,
  CURRENT_TIMESTAMP
)
ON CONFLICT (provider, provider_event_id) DO NOTHING;

-- name: GetWebhookEvent :one
SELECT *
FROM webhook_events
WHERE provider = sqlc.arg(provider)
  AND provider_event_id = sqlc.arg(provider_event_id)
LIMIT 1;

-- name: MarkWebhookEventProcessed :execrows
UPDATE webhook_events
SET
  status = 'processed',
  processed_at = CURRENT_TIMESTAMP
WHERE provider = sqlc.arg(provider)
  AND provider_event_id = sqlc.arg(provider_event_id)
  AND status IN ('received', 'failed');

-- name: MarkWebhookEventFailed :execrows
UPDATE webhook_events
SET status = 'failed'
WHERE provider = sqlc.arg(provider)
  AND provider_event_id = sqlc.arg(provider_event_id)
  AND status = 'received';
