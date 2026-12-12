CREATE TYPE "issued_ticket_status" AS ENUM (
  'valid',
  'void',
  'checked_in'
);

CREATE TABLE "issued_tickets" (
  "id" uuid PRIMARY KEY,
  "booking_item_id" uuid UNIQUE NOT NULL,
  "ticket_code_hash" varchar(255) UNIQUE NOT NULL,
  "status" issued_ticket_status NOT NULL DEFAULT 'valid',
  "issued_at" timestamptz NOT NULL,
  "checked_in_at" timestamptz,
  CONSTRAINT "fk_issued_tickets_booking_item"
    FOREIGN KEY ("booking_item_id") REFERENCES "booking_items" ("id")
);
