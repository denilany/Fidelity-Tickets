-- Drop dependent tables before the tables they reference.
DROP TABLE IF EXISTS "outbox_events";
DROP TABLE IF EXISTS "webhook_events";
DROP TABLE IF EXISTS "payment_attempts";

DROP TYPE IF EXISTS "webhook_status";
DROP TYPE IF EXISTS "payment_status";
