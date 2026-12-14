# Database migrations

Every schema change must have a matching pair:

```text
NNNNNN_description.up.sql
NNNNNN_description.down.sql
```

The `.up.sql` file applies the change. The matching `.down.sql` reverses that migration. Keep the sequence number and description identical in both filenames. Do not leave an up migration without its down migration.

Create each pair through the Makefile from the project root:

```sh
make create NAME=add_event_slug
```

This runs `migrate create -ext sql -dir db/migrations -seq add_event_slug`, which creates both files with the next sequence number. Fill in both files before applying the migration. The down migration should reverse only the changes made by its matching up migration, and should drop dependent objects before the objects they reference.

Set `DATABASE_URL` when running migrations:

```sh
export DATABASE_URL='postgres://user:password@localhost:5432/fidelity_tickets?sslmode=disable'
make up
make down       # Revert the latest migration only
make down-all   # Revert every migration; this removes the schema and data
```

`make up` applies all pending migrations. `make down` reverts one migration by default so a rollback is deliberate and incremental.

Once an up migration has been applied in a shared environment, treat it as immutable. Make later changes in a new paired migration instead of rewriting migration history.

The schema is split into ordered migrations beginning with `000001_core_catalog.up.sql` and its rollback, `000001_core_catalog.down.sql`.
