CREATE TYPE "event_status" AS ENUM (
  'draft',
  'published',
  'on_sale',
  'paused',
  'cancelled',
  'completed'
);

CREATE TYPE "event_ticket_status" AS ENUM (
  'available',
  'held',
  'sold',
  'unavailable'
);

CREATE TYPE "booking_status" AS ENUM (
  'pending',
  'payment_pending',
  'confirmed',
  'expired',
  'cancelled',
  'failed'
);

CREATE TYPE "payment_status" AS ENUM (
  'created',
  'processing',
  'succeeded',
  'failed',
  'cancelled',
  'refunded'
);

CREATE TYPE "issued_ticket_status" AS ENUM (
  'valid',
  'void',
  'checked_in'
);

CREATE TYPE "webhook_status" AS ENUM (
  'received',
  'processed',
  'failed'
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
  "sort_order" int
);

CREATE TABLE "seats" (
  "id" uuid PRIMARY KEY,
  "section_id" uuid NOT NULL,
  "row_label" varchar(40) NOT NULL,
  "seat_number" varchar(40) NOT NULL,
  "map_x" decimal(10,4),
  "map_y" decimal(10,4)
);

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
  "updated_at" timestamptz NOT NULL
);

CREATE TABLE "event_performers" (
  "event_id" uuid NOT NULL,
  "performer_id" uuid NOT NULL,
  "billing_order" int NOT NULL DEFAULT 1,
  PRIMARY KEY ("event_id", "performer_id")
);

CREATE TABLE "bookings" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "event_id" uuid NOT NULL,
  "status" booking_status NOT NULL DEFAULT 'pending',
  "expires_at" timestamptz,
  "total_amount_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "idempotency_key" varchar(255) NOT NULL,
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL
);

CREATE TABLE "event_tickets" (
  "id" uuid PRIMARY KEY,
  "event_id" uuid NOT NULL,
  "seat_id" uuid NOT NULL,
  "price_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "status" event_ticket_status NOT NULL DEFAULT 'available',
  "assigned_booking_id" uuid,
  "hold_expires_at" timestamptz,
  "version" int NOT NULL DEFAULT 1,
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL
);

CREATE TABLE "booking_items" (
  "id" uuid PRIMARY KEY,
  "booking_id" uuid NOT NULL,
  "event_ticket_id" uuid NOT NULL,
  "price_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "created_at" timestamptz NOT NULL
);

CREATE TABLE "payment_attempts" (
  "id" uuid PRIMARY KEY,
  "booking_id" uuid NOT NULL,
  "provider" varchar(80) NOT NULL,
  "provider_payment_id" varchar(255),
  "idempotency_key" varchar(255) NOT NULL,
  "status" payment_status NOT NULL DEFAULT 'created',
  "amount_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL
);

CREATE TABLE "issued_tickets" (
  "id" uuid PRIMARY KEY,
  "booking_item_id" uuid UNIQUE NOT NULL,
  "ticket_code_hash" varchar(255) UNIQUE NOT NULL,
  "status" issued_ticket_status NOT NULL DEFAULT 'valid',
  "issued_at" timestamptz NOT NULL,
  "checked_in_at" timestamptz
);

CREATE TABLE "webhook_events" (
  "id" uuid PRIMARY KEY,
  "provider" varchar(80) NOT NULL,
  "provider_event_id" varchar(255) NOT NULL,
  "event_type" varchar(160) NOT NULL,
  "status" webhook_status NOT NULL DEFAULT 'received',
  "payload" jsonb,
  "received_at" timestamptz NOT NULL,
  "processed_at" timestamptz
);

CREATE TABLE "outbox_events" (
  "id" uuid PRIMARY KEY,
  "aggregate_type" varchar(100) NOT NULL,
  "aggregate_id" uuid NOT NULL,
  "event_type" varchar(160) NOT NULL,
  "payload" jsonb NOT NULL,
  "created_at" timestamptz NOT NULL,
  "published_at" timestamptz,
  "attempts" int NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX ON "sections" ("venue_id", "name");

CREATE UNIQUE INDEX ON "seats" ("section_id", "row_label", "seat_number");

CREATE INDEX ON "events" ("venue_id", "starts_at");

CREATE INDEX ON "events" ("status", "sales_start_at");

CREATE UNIQUE INDEX ON "bookings" ("user_id", "idempotency_key");

CREATE INDEX ON "bookings" ("event_id", "status");

CREATE INDEX ON "bookings" ("status", "expires_at");

CREATE UNIQUE INDEX ON "event_tickets" ("event_id", "seat_id");

CREATE INDEX ON "event_tickets" ("event_id", "status");

CREATE INDEX ON "event_tickets" ("assigned_booking_id");

CREATE UNIQUE INDEX ON "booking_items" ("booking_id", "event_ticket_id");

CREATE INDEX ON "booking_items" ("event_ticket_id");

CREATE UNIQUE INDEX ON "payment_attempts" ("provider", "provider_payment_id");

CREATE UNIQUE INDEX ON "payment_attempts" ("provider", "idempotency_key");

CREATE INDEX ON "payment_attempts" ("booking_id", "created_at");

CREATE UNIQUE INDEX ON "webhook_events" ("provider", "provider_event_id");

CREATE INDEX ON "webhook_events" ("status", "received_at");

CREATE INDEX ON "outbox_events" ("published_at", "created_at");

CREATE INDEX ON "outbox_events" ("aggregate_type", "aggregate_id", "created_at");

ALTER TABLE "sections" ADD FOREIGN KEY ("venue_id") REFERENCES "venues" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "seats" ADD FOREIGN KEY ("section_id") REFERENCES "sections" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "events" ADD FOREIGN KEY ("venue_id") REFERENCES "venues" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "event_performers" ADD FOREIGN KEY ("event_id") REFERENCES "events" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "event_performers" ADD FOREIGN KEY ("performer_id") REFERENCES "performers" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("event_id") REFERENCES "events" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "event_tickets" ADD FOREIGN KEY ("event_id") REFERENCES "events" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "event_tickets" ADD FOREIGN KEY ("seat_id") REFERENCES "seats" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "event_tickets" ADD FOREIGN KEY ("assigned_booking_id") REFERENCES "bookings" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "booking_items" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "booking_items" ADD FOREIGN KEY ("event_ticket_id") REFERENCES "event_tickets" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "payment_attempts" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "issued_tickets" ADD FOREIGN KEY ("booking_item_id") REFERENCES "booking_items" ("id") DEFERRABLE INITIALLY IMMEDIATE;

CREATE TABLE "bookings_bookings" (
  "bookings_user_id" uuid,
  "bookings_event_id" uuid,
  PRIMARY KEY ("bookings_user_id", "bookings_event_id")
);

ALTER TABLE "bookings_bookings" ADD FOREIGN KEY ("bookings_user_id") REFERENCES "bookings" ("user_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings_bookings" ADD FOREIGN KEY ("bookings_event_id") REFERENCES "bookings" ("event_id") DEFERRABLE INITIALLY IMMEDIATE;

