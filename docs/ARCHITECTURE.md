# Fidelity Tickets: Architecture

## Status and reference

This document records the current architecture for Fidelity Tickets, an event ticketing platform for popular concerts with assigned seats.

**Design and implementation checkpoint:** requirements, entities, APIs, and the high-level design are recorded. The five migration pairs and the initial sqlc query set are in place. The intended reservation architecture retains Redis for temporary per-seat locks and PostgreSQL for durable booking state and the final no-double-booking check. Application services have not yet connected these pieces. Before implementing that flow, finalize multi-seat atomicity, lock ownership and expiry, Redis/database recovery, and payment compensation behavior.

## Domain model

The model separates the physical seating layout from the event-specific inventory. A venue seat can be reused across different events; a ticket represents the right to occupy that seat for one event.

| Entity | Responsibility |
|---|---|
| Performer | Artist or group associated with one or more events. |
| Venue | Concert location and its seating layout. |
| Seat | Physical position in a venue, identified by section, row, and seat number. |
| Event | A particular performance at a venue and time, associated with a performer. |
| Ticket | Event-specific inventory for a seat, with price and availability/sale state. |
| User | Fan using the platform. |
| Booking | A fan's reservation or purchase attempt for one or more event tickets. |
| Payment | Payment attempt associated with a booking, including provider reference and state. |

```mermaid
erDiagram
    PERFORMER ||--o{ EVENT : performs_at
    VENUE ||--o{ EVENT : hosts
    VENUE ||--o{ SEAT : contains
    EVENT ||--o{ TICKET : offers
    SEAT ||--o{ TICKET : has_event_inventory
    USER ||--o{ BOOKING : creates
    BOOKING ||--|{ BOOKING_TICKET : includes
    TICKET ||--o| BOOKING_TICKET : assigned_to
    BOOKING ||--o{ PAYMENT : has_attempts
```

The current relational schema is defined in `db/migrations/000001_core_catalog` through `000005_ticket_issuance`. It includes event-specific seat inventory, bookings, booking items, payment attempts, webhook deduplication, outbox events, and issued tickets. The migration set and sqlc queries are a starting implementation of this model; transaction boundaries and several concurrency invariants still need to be finalized in the service layer.

## Initial APIs

These are conceptual API shapes and can change as the design deepens.

### View event and seat map

```http
GET /events/{eventId}
```

Returns event, performer, venue, seating layout, and ticket availability needed to render the event page.

### Search events

```http
GET /events/search?keyword={keyword}&start={date}&end={date}&pageSize={size}&page={number}
```

Returns a paginated list of matching events.

### Reserve seats and create a booking

```http
POST /bookings
{
  "eventId": "event_123",
  "ticketIds": ["ticket_45", "ticket_46"],
  "idempotencyKey": "client-generated-key"
}
```

The server returns a `bookingId` and `expiresAt` after acquiring temporary seat locks and persisting the holds. Payment starts in a separate request. The payment provider's webhook confirms the booking asynchronously.

## High-level design (target)

This diagram describes the intended system architecture; several services and integrations are not implemented yet.

```mermaid
flowchart LR
    Fan[Fan web or mobile app] --> Gateway[API Gateway]
    Gateway --> EventService[Event Service]
    Gateway --> BookingService[Booking Service]
    EventService --> Search[(Indexed PostgreSQL queries; dedicated search later if needed)]
    EventService --> DB[(PostgreSQL)]
    BookingService --> Redis[(Redis seat locks with TTL)]
    BookingService --> DB
    BookingService --> PaymentProvider[Payment provider]
    PaymentProvider --> Webhook[Webhook handler]
    Webhook --> DB
    DB --> Publisher[Outbox publisher]
    Publisher --> Queue[Queue]
    Queue --> Workers[Ticket and notification workers]
```

Redis controls short-lived seat contention during checkout. PostgreSQL remains the durable record of ticket, booking, and payment state, and its conditional updates inside a transaction are the final safeguard if a Redis lock expires, disappears, or is acquired inconsistently. Redis and PostgreSQL are separate systems, so recovery and reconciliation are part of the design.

### Event viewing and search

The API Gateway routes read requests to the Event Service. The service returns event and venue information and queries ticket inventory for the seat map. Search begins with indexed database queries; a dedicated search index is an optimization to evaluate in the search deep dive.

Event pages and seat maps are read-heavy. Static information such as event descriptions, performer details, and venue layouts can be cached as the design evolves. Availability changes more often and needs separate freshness decisions.

### Booking and seat ownership

The API Gateway routes booking requests to the Booking Service. Redis provides temporary per-seat locks with an expiry. For a booking with multiple seats, the service acquires locks in a stable order and releases all acquired locks if any requested seat cannot be locked. It then uses a short PostgreSQL transaction to create the booking and booking items and conditionally mark every ticket held by that booking. If any ticket update fails, the whole transaction rolls back and the service releases the Redis locks. Ticket inventory and booking data share PostgreSQL because they are tightly coupled by the booking invariant and need an atomic update.

The existing `HoldEventTicket` sqlc query is a conditional database claim for one ticket. It does not acquire a Redis lock, coordinate a multi-seat transaction, or implement the booking service. The application layer must use it within a transaction and verify that every requested ticket was claimed. Do not hold a PostgreSQL transaction open while calling the payment provider.

## Planned Redis reservation and payment flow

The intended flow is:

1. Fan requests one or more seats. The service validates the request and derives a stable idempotency key, booking ID, and checkout expiry; it does not persist a booking yet.
2. Booking Service acquires a Redis lock for each event ticket using a unique owner token and a TTL. It acquires tickets in a stable order. If any lock fails, it releases the locks it already acquired using an owner-checked delete and returns a conflict.
3. In a short PostgreSQL transaction, the service inserts the pending booking and booking items and marks each corresponding `event_tickets` row held by that booking, with the same expiry. The conditional update must succeed for every requested ticket. If not, the transaction rolls back and the Redis locks are released.
4. The service commits before initiating payment. It uses a stable payment idempotency key and records the payment attempt.
5. The webhook endpoint verifies the provider signature, records the provider event ID once, and acknowledges delivery promptly. Processing then confirms payment and, in one database transaction, marks the held tickets sold, confirms the booking, issues tickets, and writes outbox events. Repeated webhook delivery must be idempotent.
6. An expiry worker finds expired pending bookings, releases held inventory in PostgreSQL, and attempts an owner-checked Redis release. Redis TTL expiry remains a cleanup fallback. The worker and webhook must serialize through the database state so only one outcome can claim the seats.
7. If payment succeeds after the hold expired or seats were reassigned, the final database condition fails. The system must trigger a refund or another explicit compensation and reconciliation path; it must not sell a ticket whose hold no longer belongs to the booking.

The `event_tickets.version` column is incremented by the current hold queries, but no query currently checks an expected version. The final implementation must either use that column for optimistic concurrency or rely on conditional row updates/locking consistently. Redis locks reduce contention and improve checkout ownership; PostgreSQL remains authoritative for durable ticket state.

## Deep dives still to complete

1. **Reservation and contention:** finalize Redis key format, owner tokens, lock TTL/renewal, all-or-none multi-seat acquisition, database transaction boundaries, retries, expiry races, and compensation.
2. **Read scaling:** cache static event data and seat maps; decide how fresh availability must be.
3. **Popular events:** seat map staleness, real-time updates (such as SSE), and a virtual waiting queue to limit admitted booking traffic.
4. **Search:** query patterns, database indexes, and whether a dedicated search system is justified.
5. **Final design and production concerns:** payment reconciliation, observability, failure recovery, security, capacity targets, deployment, backups, and operational runbooks.

## Decisions and open questions

| Topic | Current position | To resolve |
|---|---|---|
| Initial product | Popular concert with assigned seats | Exact sample concert and venue data |
| Core consistency boundary | Ticket and booking updates in one PostgreSQL transaction | Finalize conditional updates or version checks, multi-ticket rollback, and retry behavior |
| Hold mechanism | Redis locks with TTL manage temporary seat contention; PostgreSQL remains the durable inventory authority and final sale safeguard | Lock key format, owner tokens, renewal, failure recovery, and reconciliation |
| Payment | External provider with webhook-based confirmation | Provider, idempotency strategy, timeout behavior, refunds, and reconciliation |
| Search | Start with indexed SQL queries | Query indexes and measured latency; dedicated search engine only if requirements/load justify it |
| Peak capacity | Article's 10-million-user example is an aspirational scenario | Define measurable request rate, concurrent users, latency objective, and acceptable queue time |
| Real-time seat updates | Consider SSE in its deep dive | Whether this complexity improves the intended user experience |

