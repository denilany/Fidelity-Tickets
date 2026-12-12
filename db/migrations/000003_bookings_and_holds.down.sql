DROP INDEX "idx_event_tickets_assigned_booking";

ALTER TABLE "event_tickets"
  DROP CONSTRAINT "fk_event_tickets_assigned_booking",
  DROP COLUMN "hold_expires_at",
  DROP COLUMN "assigned_booking_id";

DROP TABLE IF EXISTS "booking_items";
DROP TABLE IF EXISTS "bookings";

DROP TYPE IF EXISTS "booking_status";
