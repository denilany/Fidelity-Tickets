-- Drop dependent tables before the tables they reference.
DROP TABLE IF EXISTS "issued_tickets";

DROP TYPE IF EXISTS "issued_ticket_status";
