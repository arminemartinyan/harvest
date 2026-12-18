# HarvestLink — B2B Algorithmic Crop Yield & Reverse Pricing Marketplace

HarvestLink is an educational backend prototype for aggregating forecast harvest supply from regional smallholder farmers and matching it with bulk demand from restaurant groups and other institutional buyers.

## Project modules

- **Farmer & buyer registry:** basic profiles for suppliers and institutional purchasers.
- **Commodity knowledge taxonomy:** commodity code, category, unit, base wholesale price and default shelf-life metadata.
- **Supply pooling:** buyer demand pools aggregate farmer contributions and preserve supplier-level availability/expiry dates.
- **Explainable pricing engine:** deterministic bulk tiers, seasonal price factor and shelf-life adjustment; quote recalculation occurs inside the contribution transaction.
- **Buyer orders:** records buyer orders against a demand pool using the current indicative quote.
- **Contract worker:** periodically checks target volumes and generates one contract record for each eligible pool.
- **Escrow ledger placeholder:** stores pending deposit/escrow records without moving real money.
- **Dispatch queue:** creates a notification record when a pool reaches its target.
- **Audit-ready schema:** includes an audit event table for future event logging.

## Technology

Java 21 · Spring Boot 3.5 · Spring Web · Spring JDBC · Bean Validation · PostgreSQL 16 · Maven · Docker Compose

## Run with Docker

```bash
docker compose up --build
```

The API is available at `http://localhost:8080/api`. Health check: `GET /api/health`.

To stop: `docker compose down`. To remove the local database volume as well: `docker compose down -v`.

## Run locally

1. Install Java 21, Maven and PostgreSQL 16.
2. Create a PostgreSQL database named `harvestlink` and a user with permissions to create tables.
3. Copy `.env.example` to `.env` and set your database credentials. Export the variables in your shell (Spring does not automatically load `.env`).
4. Run `mvn spring-boot:run`.
5. Run tests with `mvn test`.

The schema is initialized from `src/main/resources/schema.sql` at startup. For a real deployment, replace automatic schema initialization with Flyway or Liquibase migrations.

## End-to-end demo

Start the API and create a farmer, buyer, commodity and pool. Use the IDs returned by each request:

```bash
curl -X POST localhost:8080/api/farmers -H 'Content-Type: application/json' -d '{"name":"Ararat Family Farm","region":"Ararat","phone":"+37499111222"}'
curl -X POST localhost:8080/api/buyers -H 'Content-Type: application/json' -d '{"name":"Yerevan Restaurant Group","address":"Yerevan, Armenia","contactEmail":"procurement@example.am"}'
curl -X POST localhost:8080/api/commodities -H 'Content-Type: application/json' -d '{"code":"TOMATO","name":"Tomato","category":"Vegetables","basePrice":450,"unit":"kg","shelfLifeDays":7}'
curl -X POST localhost:8080/api/pools -H 'Content-Type: application/json' -d '{"commodityId":1,"buyerId":1,"targetVolume":100,"seasonFactor":1.0}'
curl -X POST localhost:8080/api/pools/1/contributions -H 'Content-Type: application/json' -d '{"farmerId":1,"volume":60,"availableFrom":"2027-01-05","expiryDate":"2027-01-12"}'
curl -X POST localhost:8080/api/pools/1/contributions -H 'Content-Type: application/json' -d '{"farmerId":2,"volume":50,"availableFrom":"2027-01-05","expiryDate":"2027-01-10"}'
curl localhost:8080/api/pools/1
curl localhost:8080/api/contracts
curl localhost:8080/api/notifications
```

## API overview

| Method | Endpoint | Purpose |
|---|---|---|
| POST / GET | `/api/farmers` | Create/list farmers |
| POST / GET | `/api/buyers` | Create/list buyers |
| POST / GET | `/api/commodities` | Create/list active commodity taxonomy entries |
| POST / GET | `/api/pools` | Create/list buyer demand pools |
| GET | `/api/pools/{id}` | View current pool status and indicative quote |
| POST / GET | `/api/pools/{id}/contributions` | Add/list farmer supply contributions |
| POST / GET | `/api/orders` | Place/list buyer orders |
| GET | `/api/contracts` | List generated contract records and escrow state |
| POST | `/api/escrow/deposits` | Create a pending deposit ledger record |
| GET | `/api/notifications` | View queued dispatch notifications |
| POST | `/api/pools/clear-eligible` | Manually trigger contract/dispatch worker |
| GET | `/api/health` | Health endpoint |

## Pricing logic (prototype rules)

1. Start from the commodity's base wholesale price.
2. Multiply by the pool's seasonal factor (for example, `1.10` means a 10% seasonal premium).
3. Apply volume discount tiers: 0% below 100 kg, 3% at 100 kg, 6% at 300 kg, and 10% at 600 kg.
4. Add a shelf-life pressure adjustment: +2 percentage points when the shortest remaining shelf life is 2 days or less; +1 point when it is 3–5 days.
5. Cap the total discount at 15% and round the resulting unit price to two decimal places.

These values are transparent demonstration assumptions, not verified Armenian market prices. They must be calibrated using researched commodity, seasonality and logistics data before commercial use.

## Important limitations / production work still required

- **No real escrow/payment integration:** deposit entries are pending database records only. No bank, payment gateway, custody or money transfer is connected.
- **No legally binding e-signature:** generated contracts are database records, not signed legal agreements.
- **No outbound messaging provider:** dispatch messages are queued in PostgreSQL; no email/SMS is sent.
- **No authentication or authorization:** endpoints are open for academic demonstration. Add Spring Security, roles, identity verification and access policies before deployment.
- **No live market data:** base prices and seasonal factors are supplied by API users; connect trusted price feeds and add governance/approval.
- **No inventory quality workflow:** grading, inspection, cold-chain tracking, traceability, returns and spoilage claims are future modules.
- **Operational hardening:** add migrations, structured audit logging, idempotency keys, observability, rate limits, backups, integration tests and a durable queue for production.

## Suggested next development steps

1. Add Spring Security and separate farmer, buyer and administrator roles.
2. Add price-rule configuration tables and administrator approval history.
3. Integrate a payment provider in sandbox mode, then implement verified escrow callbacks.
4. Generate PDF contracts and integrate a legally appropriate electronic-signature provider.
5. Connect email/SMS dispatch notifications and retry/dead-letter handling.
6. Add integration tests using Testcontainers and CI using GitHub Actions.

## Repository structure

```text
harvestlink/
├── src/main/java/am/ufar/harvestlink/   # REST API, services, pricing and worker
├── src/main/resources/schema.sql        # PostgreSQL schema
├── src/test/java/                      # Unit tests
├── compose.yaml
├── Dockerfile
├── pom.xml
├── .env.example
├── Makefile
└── README.md
```
