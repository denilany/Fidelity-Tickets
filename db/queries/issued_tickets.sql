-- name: CreateIssuedTicket :one
INSERT INTO issued_tickets (
  id,
  booking_item_id,
  ticket_code_hash,
  status,
  issued_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(booking_item_id),
  sqlc.arg(ticket_code_hash),
  'valid',
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: ListIssuedTicketsByBooking :many
SELECT it.*
FROM issued_tickets AS it
JOIN booking_items AS bi ON bi.id = it.booking_item_id
WHERE bi.booking_id = sqlc.arg(booking_id)
ORDER BY it.issued_at, it.id;

-- name: GetIssuedTicketByCodeHash :one
SELECT *
FROM issued_tickets
WHERE ticket_code_hash = sqlc.arg(ticket_code_hash)
LIMIT 1;

-- name: CheckInIssuedTicket :one
UPDATE issued_tickets
SET
  status = 'checked_in',
  checked_in_at = CURRENT_TIMESTAMP
WHERE ticket_code_hash = sqlc.arg(ticket_code_hash)
  AND status = 'valid'
RETURNING *;

-- name: VoidIssuedTicket :execrows
UPDATE issued_tickets
SET status = 'void'
WHERE id = sqlc.arg(id)
  AND status = 'valid';
