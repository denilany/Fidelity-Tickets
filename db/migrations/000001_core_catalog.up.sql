CREATE TYPE "event_status" AS ENUM (
  'draft',
  'published',
  'on_sale',
  'paused',
  'cancelled',
  'completed'
);

CREATE TABLE "users" (
  "id" uuid PRIMARY KEY,
  "email" varchar(320) UNIQUE NOT NULL,
  "full_name" varchar(200),
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL
);

CREATE TABLE "performers" (
  "id" uuid PRIMARY KEY,
  "name" varchar(200) NOT NULL,
  "description" text,
  "created_at" timestamptz NOT NULL
);

CREATE TABLE "venues" (
  "id" uuid PRIMARY KEY,
  "name" varchar(200) NOT NULL,
  "address" text,
  "city" varchar(120),
  "country_code" char(2),
  "timezone" varchar(64) NOT NULL,
  "created_at" timestamptz NOT NULL
);

CREATE TABLE "sections" (
  "id" uuid PRIMARY KEY,
  "venue_id" uuid NOT NULL,
  "name" varchar(120) NOT NULL,
  "level" varchar(80),
  "sort_order" int,
  CONSTRAINT "fk_sections_venue"
    FOREIGN KEY ("venue_id") REFERENCES "venues" ("id")
);

CREATE UNIQUE INDEX "uq_sections_venue_name"
  ON "sections" ("venue_id", "name");

CREATE TABLE "seats" (
  "id" uuid PRIMARY KEY,
  "section_id" uuid NOT NULL,
  "row_label" varchar(40) NOT NULL,
  "seat_number" varchar(40) NOT NULL,
  "map_x" decimal(10,4),
  "map_y" decimal(10,4),
  CONSTRAINT "fk_seats_section"
    FOREIGN KEY ("section_id") REFERENCES "sections" ("id")
);

CREATE UNIQUE INDEX "uq_seats_section_row_number"
  ON "seats" ("section_id", "row_label", "seat_number");

CREATE TABLE "events" (
  "id" uuid PRIMARY KEY,
  "venue_id" uuid NOT NULL,
  "name" varchar(240) NOT NULL,
  "description" text,
  "starts_at" timestamptz NOT NULL,
  "doors_open_at" timestamptz,
  "sales_start_at" timestamptz,
  "status" event_status NOT NULL DEFAULT 'draft',
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL,
  CONSTRAINT "fk_events_venue"
    FOREIGN KEY ("venue_id") REFERENCES "venues" ("id")
);

CREATE INDEX "idx_events_venue_starts_at"
  ON "events" ("venue_id", "starts_at");

CREATE INDEX "idx_events_status_sales_start"
  ON "events" ("status", "sales_start_at");

CREATE TABLE "event_performers" (
  "event_id" uuid NOT NULL,
  "performer_id" uuid NOT NULL,
  "billing_order" int NOT NULL DEFAULT 1,
  PRIMARY KEY ("event_id", "performer_id"),
  CONSTRAINT "fk_event_performers_event"
    FOREIGN KEY ("event_id") REFERENCES "events" ("id"),
  CONSTRAINT "fk_event_performers_performer"
    FOREIGN KEY ("performer_id") REFERENCES "performers" ("id")
);
