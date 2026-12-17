-- name: CreateUser :one
INSERT INTO users (
  id,
  email,
  full_name,
  created_at,
  updated_at
) VALUES (
  sqlc.arg(id),
  sqlc.arg(email),
  sqlc.narg(full_name),
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP
)
RETURNING *;

-- name: GetUserByID :one
SELECT *
FROM users
WHERE id = sqlc.arg(id)
LIMIT 1;

-- name: GetUserByEmail :one
SELECT *
FROM users
WHERE email = sqlc.arg(email)
LIMIT 1;

-- name: UpdateUser :one
UPDATE users
SET
  email = sqlc.arg(email),
  full_name = sqlc.narg(full_name),
  updated_at = CURRENT_TIMESTAMP
WHERE id = sqlc.arg(id)
RETURNING *;
