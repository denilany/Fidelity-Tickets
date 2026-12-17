-- name: CreateBooking :one
INSERT INTO bookings (
  id,
  user_id,
  event_id,
  status,
  expires_at,
  total_amount_minor,
  currency,
  idempotency_key,
  created_at,
  updated_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(user_id),
  sqlc.arg(event_id),
  'pending',
  sqlc.arg(expires_at),
  sqlc.arg(total_amount_minor),
  sqlc.arg(currency),
  sqlc.arg(idempotency_key),
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: GetBookingByID :one
SELECT *
FROM bookings
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: GetBookingByUserAndIdempotencyKey :one
SELECT *
FROM bookings
WHERE user_id = sqlc.arg(user_id)
  AND idempotency_key = sqlc.arg(idempotency_key)
LIMIT 1;

-- name: ListBookingsByUser :many
SELECT *
FROM bookings
WHERE user_id = sqlc.arg(user_id)
ORDER BY created_at DESC, id DESC
LIMIT sqlc.arg(page_size)::int
OFFSET sqlc.arg(page_offset)::int;

-- name: AddBookingItem :one
INSERT INTO booking_items (
  id,
  booking_id,
  event_ticket_id,
  price_minor,
  currency,
  created_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(booking_id),
  sqlc.arg(event_ticket_id),
  sqlc.arg(price_minor),
  sqlc.arg(currency),
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: ListBookingItems :many
SELECT
  bi.id,
  bi.booking_id,
  bi.event_ticket_id,
  bi.price_minor,
  bi.currency,
  bi.created_at,
  et.seat_id,
  et.event_id,
  s.row_label,
  s.seat_number,
  sec.name AS section_name
FROM booking_items AS bi
JOIN event_tickets AS et ON et.id = bi.event_ticket_id
JOIN seats AS s ON s.id = et.seat_id
JOIN sections AS sec ON sec.id = s.section_id
WHERE bi.booking_id = sqlc.arg(booking_id)
ORDER BY sec.sort_order NULLS LAST, sec.name, s.row_label, s.seat_number;

-- name: MarkBookingPaymentPending :one
UPDATE bookings
SET
  status = 'payment_pending',
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(id)
  AND status = 'pending'
  AND expires_at > CURRENT_TIMESTAMP
RETURNING *;

-- name: ConfirmBooking :execrows
UPDATE bookings
SET
  status = 'confirmed',
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(id)
  AND status = 'payment_pending';

-- name: CancelBooking :execrows
UPDATE bookings
SET
  status = 'cancelled',
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND status IN ('pending', 'payment_pending');
