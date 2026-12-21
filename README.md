# Fidelity Tickets

Fidelity Tickets is an event ticketing platform for popular concerts with assigned seats. Fans can browse and search events, view seat maps, reserve seats during checkout, and complete a purchase.

## Documentation

- [Project brief](docs/PROJECT_BRIEF.md): what the product is intended to do, scope, requirements, and current design checkpoint.
- [Architecture](docs/ARCHITECTURE.md): core entities, APIs, current high-level design, booking flow, and planned deep dives.
- [Migration guide](db/migrations/README.md): paired migration rules and how to create the next migration.

## Credits

- Design reference: [Hello Interview's Ticketmaster breakdown](https://www.hellointerview.com/learn/system-design/problem-breakdowns/ticketmaster)

## Current checkpoint

The scenario, requirements, entities, APIs, and baseline high-level design are recorded. Five database migration pairs and an initial sqlc query set are in place. The next design checkpoint is to finalize the Redis seat-lock flow, multi-seat atomicity, expiry and recovery behavior, and the PostgreSQL transaction that prevents double booking before connecting these pieces in application services.
