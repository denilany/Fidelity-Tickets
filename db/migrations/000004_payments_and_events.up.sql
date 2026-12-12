CREATE TYPE "payment_status" AS ENUM (
  'created',
  'processing',
  'succeeded',
  'failed',
  'cancelled',
  'refunded'
);

CREATE TYPE "webhook_status" AS ENUM (
  'received',
  'processed',
  'failed'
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
  "updated_at" timestamptz NOT NULL,
  CONSTRAINT "fk_payment_attempts_booking"
    FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id")
);

CREATE UNIQUE INDEX "uq_payment_attempts_provider_payment"
  ON "payment_attempts" ("provider", "provider_payment_id");

CREATE UNIQUE INDEX "uq_payment_attempts_provider_idempotency"
  ON "payment_attempts" ("provider", "idempotency_key");

CREATE INDEX "idx_payment_attempts_booking_created"
  ON "payment_attempts" ("booking_id", "created_at");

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

CREATE UNIQUE INDEX "uq_webhook_events_provider_event"
  ON "webhook_events" ("provider", "provider_event_id");

CREATE INDEX "idx_webhook_events_status_received"
  ON "webhook_events" ("status", "received_at");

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

CREATE INDEX "idx_outbox_events_published_created"
  ON "outbox_events" ("published_at", "created_at");

CREATE INDEX "idx_outbox_events_aggregate_created"
  ON "outbox_events" ("aggregate_type", "aggregate_id", "created_at");
