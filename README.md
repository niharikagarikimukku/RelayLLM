# RelayLLM

A learning-oriented foundation for an intelligent LLM gateway. This revision contains Phase 1 infrastructure and a live backend status page. Gateway routing, provider calls, quotas, authentication and analytics are not implemented yet.

## Architecture

```text
Browser → frontend → backend HTTP controller
                          |
                   gateway service (planned)
                          |
                   routing engine (planned)
                          |
                   provider adapters (planned)
                          |
                   usage and attempt records
                          |
                       PostgreSQL
                   Redis (quota state)
```

The controller handles HTTP boundaries. Services coordinate operations. The routing engine will rank eligible providers, and adapters will isolate each provider's request and response formats. A fallback coordinator will bound attempts and record outcomes. The planned authentication component will establish caller identity before gateway execution. An analytics service will aggregate persisted usage for the dashboard.

The current status endpoint is a connectivity check. It does not establish that a provider can serve requests.

## Data relationships

```text
users 1 ── * api_requests 1 ── * routing_attempts * ── 1 providers
  |              |                                  |    |
  |              └── * token_usage * ── 1 models * ──┘    |
  |                                                       └── * provider_health_records
  ├── 1 usage_budgets
  └── 1 rate_limit_configurations
routing_policies 1 ── * policy_providers * ── 1 providers
routing_policies 1 ── * api_requests
users 1 ── * audit_logs
```

The migration creates the foundation tables with foreign keys, uniqueness constraints and indexes. API-key persistence and account authentication are deferred. Timestamps default to the database clock. Later update operations must explicitly maintain updated_at. Token usage can have multiple rows per request to account for multiple attempts.

## Project layout

```text
backend/
  src/main/java/dev/relayllm/
    controller/       HTTP endpoints
    service/          planned orchestration
    domain/           planned persistence entities
    repository/       planned data access
    dto/              planned API data contracts
    config/           planned configuration
    exception/        planned error mapping
    provider/         planned provider adapters
    routing/          planned selection and fallback
  src/main/resources/db/migration/
  src/test/java/
frontend/
  src/api/            HTTP client functions
  src/pages/          page components
  src/components/     planned shared UI
  src/hooks/          planned data hooks
  src/types/          planned shared contracts
```

Directories marked planned are architectural locations, and may not exist yet.

## Run with Docker

Install Docker with Compose support. From this directory, copy .env.example to .env and set DATABASE_PASSWORD to a local development value. Then run

```sh
docker compose up --build
```

Open [the dashboard](http://localhost:3000). The backend status endpoint is at [the status API](http://localhost:8080/api/status). Compose waits for PostgreSQL, Redis and the backend health check before starting dependent services. Use `docker compose down` to stop services. Adding `-v` removes the database volume and its data.

## Local development

Use Java 21, Maven 3.9, Node.js 22, PostgreSQL and Redis. Set DATABASE_URL to a JDBC PostgreSQL URL, DATABASE_USER and DATABASE_PASSWORD to your local database settings. REDIS_HOST and REDIS_PORT default to localhost and 6379.

```sh
cd backend
mvn test
mvn spring-boot:run
```

In another terminal

```sh
cd frontend
npm install
npm run dev
```

Vite forwards /api requests to the backend on port 8080. Run `npm run build` to type-check and build the frontend. Flyway applies the migration when the backend starts against PostgreSQL.

## API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | /api/status | Foundation status |
| GET | /actuator/health | Application health |

```sh
curl http://localhost:8080/api/status
```

## Engineering notes

PostgreSQL is the durable source of truth for requests, policy definitions and usage. Redis is intended for short-lived shared quota state. Atomic operations on shared state will be needed when multiple backend instances handle requests simultaneously.

A circuit breaker prevents repeated calls to a failing provider. After a recovery interval, limited trial calls determine whether to resume normal traffic. Routing and fallback will be separate responsibilities so that selection can be tested independently from provider communication.

A database transaction can group the request outcome and usage records into one consistent commit. External provider calls should remain outside long-running database transactions. Failed persistence and retry behavior need explicit handling in the orchestration phase.

## Roadmap

1. Foundation — Maven, React, PostgreSQL, Redis, Flyway and Compose.
2. Account and API access features.
3. Provider abstraction, deterministic mock and external adapters.
4. Routing strategies, bounded fallback and circuit breakers.
5. Distributed quotas, budgets and usage accounting.
6. Developer and administrator dashboards.
7. Metrics, tracing and reliability tests.
8. Deployment validation, documentation and demonstrations.

## Current limitations

This is an early foundation, and it is not a production gateway. The status page uses live backend data. Provider integration, fallback, quota enforcement, API access, OpenAPI, observability dashboards and full integration tests remain unimplemented. No provider credentials are included. End-to-end startup requires a working Docker installation and network access to pull images and dependencies.

