-- name: GetEventTicketByID :one
SELECT *
FROM event_tickets
WHERE id = sqlc.arg(ticket_id)
LIMIT 1;

-- name: GetEventSeatMap :many
SELECT
  et.id AS event_ticket_id,
  et.event_id,
  et.seat_id,
  et.price_minor,
  et.currency,
  CASE
    WHEN et.status = 'held' AND et.hold_expires_at <= CURRENT_TIMESTAMP
      THEN 'available'::event_ticket_status
    ELSE et.status
  END AS status,
  et.hold_expires_at,
  sec.id AS section_id,
  sec.name AS section_name,
  sec.level AS section_level,
  sec.sort_order AS section_sort_order,
  s.row_label,
  s.seat_number,
  s.map_x,
  s.map_y
FROM event_tickets AS et
JOIN seats AS s ON s.id = et.seat_id
JOIN sections AS sec ON sec.id = s.section_id
WHERE et.event_id = sqlc.arg(event_id)
ORDER BY sec.sort_order NULLS LAST, sec.name, s.row_label, s.seat_number;

-- name: HoldEventTicket :one
WITH hold_params AS (
  SELECT
    sqlc.arg(ticket_id)::uuid AS ticket_id,
    sqlc.arg(event_id)::uuid AS event_id,
    sqlc.arg(booking_id)::uuid AS booking_id,
    sqlc.arg(hold_expires_at)::timestamptz AS hold_expires_at
)
UPDATE event_tickets AS et
SET
  status = 'held',
  assigned_booking_id = hp.booking_id,
  hold_expires_at = hp.hold_expires_at,
  version = et.version + 1,
  updated_at = CURRENT_TIMESTAMP
FROM hold_params AS hp
WHERE et.id = hp.ticket_id
  AND et.event_id = hp.event_id
  AND hp.hold_expires_at > CURRENT_TIMESTAMP
  AND (et.status = 'available'
       OR (et.status = 'held' AND et.hold_expires_at <= CURRENT_TIMESTAMP)
       OR (et.status = 'held' AND et.assigned_booking_id = hp.booking_id))
  AND EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.id = hp.booking_id
      AND b.event_id = et.event_id
      AND b.status = 'pending'
      AND b.expires_at >= hp.hold_expires_at
  )
RETURNING et.*;

-- name: ReleaseBookingTicketHold :execrows
UPDATE event_tickets
SET
  status = 'available',
  assigned_booking_id = NULL,
  hold_expires_at = NULL,
  version = version + 1,
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(ticket_id)
  AND assigned_booking_id = sqlc.arg(booking_id)
  AND status = 'held';

-- name: MarkBookingTicketsSold :execrows
UPDATE event_tickets
SET
  status = 'sold',
  hold_expires_at = NULL,
  version = version + 1,
  updated_at = CURRENT_TIMESTAMP
WHERE assigned_booking_id = sqlc.arg(booking_id)
  AND status = 'held'
  AND hold_expires_at > CURRENT_TIMESTAMP;

-- name: ExpireBookingsAndReleaseHolds :exec
WITH expired_bookings AS (
  UPDATE bookings
  SET
    status = 'expired',
    updated_at = CURRENT_TIMESTAMP
  WHERE status IN ('pending', 'payment_pending')
    AND expires_at <= CURRENT_TIMESTAMP
  RETURNING id
)
UPDATE event_tickets AS et
SET
  status = 'available',
  assigned_booking_id = NULL,
  hold_expires_at = NULL,
  version = et.version + 1,
  updated_at = CURRENT_TIMESTAMP
FROM expired_bookings AS eb
WHERE et.assigned_booking_id = eb.id
  AND et.status = 'held';
