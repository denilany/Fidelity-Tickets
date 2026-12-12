CREATE TYPE "booking_status" AS ENUM (
  'pending',
  'payment_pending',
  'confirmed',
  'expired',
  'cancelled',
  'failed'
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
  "updated_at" timestamptz NOT NULL,
  CONSTRAINT "fk_bookings_user"
    FOREIGN KEY ("user_id") REFERENCES "users" ("id"),
  CONSTRAINT "fk_bookings_event"
    FOREIGN KEY ("event_id") REFERENCES "events" ("id")
);

CREATE UNIQUE INDEX "uq_bookings_user_idempotency_key"
  ON "bookings" ("user_id", "idempotency_key");

CREATE INDEX "idx_bookings_event_status"
  ON "bookings" ("event_id", "status");

CREATE INDEX "idx_bookings_status_expires_at"
  ON "bookings" ("status", "expires_at");

CREATE TABLE "booking_items" (
  "id" uuid PRIMARY KEY,
  "booking_id" uuid NOT NULL,
  "event_ticket_id" uuid NOT NULL,
  "price_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "created_at" timestamptz NOT NULL,
  CONSTRAINT "fk_booking_items_booking"
    FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id"),
  CONSTRAINT "fk_booking_items_event_ticket"
    FOREIGN KEY ("event_ticket_id") REFERENCES "event_tickets" ("id")
);

CREATE UNIQUE INDEX "uq_booking_items_booking_event_ticket"
  ON "booking_items" ("booking_id", "event_ticket_id");

CREATE INDEX "idx_booking_items_event_ticket"
  ON "booking_items" ("event_ticket_id");

ALTER TABLE "event_tickets"
  ADD COLUMN "assigned_booking_id" uuid,
  ADD COLUMN "hold_expires_at" timestamptz,
  ADD CONSTRAINT "fk_event_tickets_assigned_booking"
    FOREIGN KEY ("assigned_booking_id") REFERENCES "bookings" ("id");

CREATE INDEX "idx_event_tickets_assigned_booking"
  ON "event_tickets" ("assigned_booking_id");
