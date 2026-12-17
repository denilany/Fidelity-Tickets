-- name: CreatePerformer :one
INSERT INTO performers (
  id,
  name,
  description,
  created_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(name),
  sqlc.narg(description),
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: GetPerformer :one
SELECT *
FROM performers
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: ListPerformers :many
SELECT *
FROM performers
ORDER BY name, id
LIMIT sqlc.arg(page_size)::int
OFFSET sqlc.arg(page_offset)::int;

-- name: UpdatePerformerInfo :one
UPDATE performers
SET
  name = COALESCE(sqlc.narg(name)::varchar, name),
  description = COALESCE(sqlc.narg(description)::text, description)
WHERE id = sqlc.arg(id)
RETURNING *;
