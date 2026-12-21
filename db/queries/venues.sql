-- name: GetVenueByID :one
SELECT *
FROM venues
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: GetVenueByEventID :one
SELECT v.*
FROM venues AS v
JOIN events AS e ON e.venue_id = v.id
WHERE e.id = sqlc.arg(event_id)
LIMIT 1;

-- name: ListVenueSections :many
SELECT *
FROM sections
WHERE venue_id = sqlc.arg(venue_id)
ORDER BY sort_order NULLS LAST, name, id;

-- name: ListSeatsInSection :many
SELECT *
FROM seats
WHERE section_id = sqlc.arg(section_id)
ORDER BY row_label, seat_number;
