BEGIN;

-- Drop dependent tables before the tables they reference.
DROP TABLE IF EXISTS "issued_tickets";
DROP TABLE IF EXISTS "payment_attempts";
DROP TABLE IF EXISTS "booking_items";
DROP TABLE IF EXISTS "event_tickets";
DROP TABLE IF EXISTS "bookings";
DROP TABLE IF EXISTS "event_performers";
DROP TABLE IF EXISTS "events";
DROP TABLE IF EXISTS "seats";
DROP TABLE IF EXISTS "sections";
DROP TABLE IF EXISTS "venues";
DROP TABLE IF EXISTS "performers";
DROP TABLE IF EXISTS "users";
DROP TABLE IF EXISTS "webhook_events";
DROP TABLE IF EXISTS "outbox_events";

DROP TYPE IF EXISTS "webhook_status";
DROP TYPE IF EXISTS "issued_ticket_status";
DROP TYPE IF EXISTS "payment_status";
DROP TYPE IF EXISTS "booking_status";
DROP TYPE IF EXISTS "event_ticket_status";
DROP TYPE IF EXISTS "event_status";

COMMIT;
