-- name: CreatePaymentAttempt :one
INSERT INTO payment_attempts (
  id,
  booking_id,
  provider,
  provider_payment_id,
  idempotency_key,
  status,
  amount_minor,
  currency,
  created_at,
  updated_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(booking_id),
  sqlc.arg(provider),
  sqlc.narg(provider_payment_id),
  sqlc.arg(idempotency_key),
  'created',
  sqlc.arg(amount_minor),
  sqlc.arg(currency),
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: GetPaymentAttemptByID :one
SELECT *
FROM payment_attempts
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: GetPaymentAttemptByProviderID :one
SELECT *
FROM payment_attempts
WHERE provider = sqlc.arg(provider)
  AND provider_payment_id = sqlc.arg(provider_payment_id)
LIMIT 1;

-- name: UpdatePaymentAttemptStatus :one
UPDATE payment_attempts
SET
  status = sqlc.arg(status),
  provider_payment_id = COALESCE(
    sqlc.narg(provider_payment_id),
    provider_payment_id
  ),
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(id)
RETURNING *;
