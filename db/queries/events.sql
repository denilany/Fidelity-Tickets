-- name: CreateEvent :one
INSERT INTO events (
  id,
  venue_id,
  name,
  description,
  starts_at,
  doors_open_at,
  sales_start_at,
  status,
  created_at,
  updated_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(venue_id),
  sqlc.arg(name),
  sqlc.narg(description),
  sqlc.arg(starts_at),
  sqlc.narg(doors_open_at),
  sqlc.narg(sales_start_at),
  sqlc.arg(status),
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: GetEventByID :one
SELECT *
FROM events
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: GetEventDetails :one
SELECT
  e.id,
  e.name,
  e.description,
  e.starts_at,
  e.doors_open_at,
  e.sales_start_at,
  e.status,
  v.id AS venue_id,
  v.name AS venue_name,
  v.address AS venue_address,
  v.city AS venue_city,
  v.country_code AS venue_country_code,
  v.timezone AS venue_timezone
FROM events AS e
JOIN venues AS v ON v.id = e.venue_id
WHERE e.id = sqlc.arg(event_id)
LIMIT 1;

-- name: ListEventPerformers :many
SELECT
  p.id,
  p.name,
  p.description,
  p.created_at,
  ep.billing_order
FROM event_performers AS ep
JOIN performers AS p ON p.id = ep.performer_id
WHERE ep.event_id = sqlc.arg(event_id)
ORDER BY ep.billing_order, p.name;

-- name: AddPerformerToEvent :exec
INSERT INTO event_performers (event_id, performer_id, billing_order)
VALUES (
  sqlc.arg(event_id),
  sqlc.arg(performer_id),
  sqlc.arg(billing_order)
);

-- name: SearchEvents :many
WITH filters AS (
  SELECT
    NULLIF(BTRIM(sqlc.narg(keyword)::text), '') AS keyword,
    sqlc.narg(starts_after)::timestamptz AS starts_after,
    sqlc.narg(ends_before)::timestamptz AS ends_before
)
SELECT
  e.id,
  e.name,
  e.description,
  e.starts_at,
  e.doors_open_at,
  e.sales_start_at,
  e.status,
  v.id AS venue_id,
  v.name AS venue_name,
  v.city AS venue_city,
  v.country_code AS venue_country_code
FROM events AS e
JOIN venues AS v ON v.id = e.venue_id
CROSS JOIN filters AS f
WHERE e.status IN ('published', 'on_sale')
  AND (f.starts_after IS NULL OR e.starts_at >= f.starts_after)
  AND (f.ends_before IS NULL OR e.starts_at < f.ends_before)
  AND (
    f.keyword IS NULL
    OR e.name ILIKE '%' || f.keyword || '%'
    OR v.name ILIKE '%' || f.keyword || '%'
    OR v.city ILIKE '%' || f.keyword || '%'
    OR EXISTS (
      SELECT 1
      FROM event_performers AS ep
      JOIN performers AS p ON p.id = ep.performer_id
      WHERE ep.event_id = e.id
        AND p.name ILIKE '%' || f.keyword || '%'
    )
  )
ORDER BY e.starts_at, e.id
LIMIT sqlc.arg(page_size)::int
OFFSET sqlc.arg(page_offset)::int;

-- name: ListUpcomingEvents :many
SELECT
  e.id,
  e.name,
  e.description,
  e.starts_at,
  e.doors_open_at,
  e.sales_start_at,
  e.status,
  v.id AS venue_id,
  v.name AS venue_name,
  v.city AS venue_city,
  v.country_code AS venue_country_code
FROM events AS e
JOIN venues AS v ON v.id = e.venue_id
WHERE e.status IN ('published', 'on_sale')
  AND e.starts_at >= CURRENT_TIMESTAMP
ORDER BY e.starts_at, e.id
LIMIT sqlc.arg(page_size)::int
OFFSET sqlc.arg(page_offset)::int;
