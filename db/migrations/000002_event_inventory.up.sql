CREATE TYPE "event_ticket_status" AS ENUM (
  'available',
  'held',
  'sold',
  'unavailable'
);

CREATE TABLE "event_tickets" (
  "id" uuid PRIMARY KEY,
  "event_id" uuid NOT NULL,
  "seat_id" uuid NOT NULL,
  "price_minor" bigint NOT NULL,
  "currency" char(3) NOT NULL,
  "status" event_ticket_status NOT NULL DEFAULT 'available',
  "version" int NOT NULL DEFAULT 1,
  "created_at" timestamptz NOT NULL,
  "updated_at" timestamptz NOT NULL,
  CONSTRAINT "fk_event_tickets_event"
    FOREIGN KEY ("event_id") REFERENCES "events" ("id"),
  CONSTRAINT "fk_event_tickets_seat"
    FOREIGN KEY ("seat_id") REFERENCES "seats" ("id")
);

CREATE UNIQUE INDEX "uq_event_tickets_event_seat"
  ON "event_tickets" ("event_id", "seat_id");

CREATE INDEX "idx_event_tickets_event_status"
  ON "event_tickets" ("event_id", "status");
