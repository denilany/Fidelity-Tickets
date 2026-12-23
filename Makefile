MIGRATE ?= migrate
MIGRATIONS_DIR ?= db/migrations
DATABASE_URL ?=postgresql://root:secret@localhost:5445/fidelity_tickets?sslmode=disable

.PHONY: help up down down-all create postgres createdb dropdb sqlc test

help:
	@printf '%s\n' \
	  'Database migration targets:' \
	  '  make up DATABASE_URL=<url>             Apply all pending migrations' \
	  '  make down DATABASE_URL=<url>           Roll back the latest migration' \
	  '  make down-all DATABASE_URL=<url>       Roll back all migrations' \
	  '  make create NAME=<description>         Create a numbered up/down pair'

up:
	@test -n "$(DATABASE_URL)" || { echo 'Set DATABASE_URL, for example: make up DATABASE_URL=postgres://user:pass@localhost:5432/fidelity_tickets?sslmode=disable' >&2; exit 2; }
	$(MIGRATE) -path "$(MIGRATIONS_DIR)" -database "$(DATABASE_URL)" -verbose up

down:
	@test -n "$(DATABASE_URL)" || { echo 'Set DATABASE_URL, for example: make down DATABASE_URL=postgres://user:pass@localhost:5432/fidelity_tickets?sslmode=disable' >&2; exit 2; }
	$(MIGRATE) -path "$(MIGRATIONS_DIR)" -database "$(DATABASE_URL)" -verbose down 1

down-all:
	@test -n "$(DATABASE_URL)" || { echo 'Set DATABASE_URL, for example: make down-all DATABASE_URL=postgres://user:pass@localhost:5432/fidelity_tickets?sslmode=disable' >&2; exit 2; }
	$(MIGRATE) -path "$(MIGRATIONS_DIR)" -database "$(DATABASE_URL)" -verbose down

create:
	@test -n "$(NAME)" || { echo 'Usage: make create NAME=add_event_slug' >&2; exit 2; }
	$(MIGRATE) create -ext sql -dir "$(MIGRATIONS_DIR)" -seq "$(NAME)"

postgres: 
	docker run --name postgres19rcl -p 5445:5432 -e POSTGRES_USER=root -e POSTGRES_PASSWORD=secret -d postgres:19rc1-alpine

createdb:
	docker exec -it postgres19rcl createdb  --username=root --owner=root fidelity_tickets

dropdb:
	docker exec -it postgres19rcl dropdb fidelity_tickets

sqlc: 
	sqlc generate

test:
	DATABASE_URL="$(DATABASE_URL)" go test -v ./db/sqlc/atest
