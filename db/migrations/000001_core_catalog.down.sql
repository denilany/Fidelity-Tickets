-- Drop dependent tables before the tables they reference.
DROP TABLE IF EXISTS "event_performers";
DROP TABLE IF EXISTS "events";
DROP TABLE IF EXISTS "seats";
DROP TABLE IF EXISTS "sections";
DROP TABLE IF EXISTS "venues";
DROP TABLE IF EXISTS "performers";
DROP TABLE IF EXISTS "users";

DROP TYPE IF EXISTS "event_status";
