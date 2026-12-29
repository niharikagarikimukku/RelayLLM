CREATE TABLE users (
    id UUID PRIMARY KEY,
    email VARCHAR(254) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE providers (
    id UUID PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    enabled BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE models (
    id UUID PRIMARY KEY,
    provider_id UUID NOT NULL REFERENCES providers(id),
    name VARCHAR(160) NOT NULL,
    input_cost_per_million NUMERIC(18, 8) NOT NULL DEFAULT 0 CHECK (input_cost_per_million >= 0),
    output_cost_per_million NUMERIC(18, 8) NOT NULL DEFAULT 0 CHECK (output_cost_per_million >= 0),
    UNIQUE (provider_id, name)
);
CREATE TABLE routing_policies (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    strategy VARCHAR(32) NOT NULL CHECK (strategy IN ('PRIORITY', 'COST', 'AVAILABILITY')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE policy_providers (
    policy_id UUID NOT NULL REFERENCES routing_policies(id),
    provider_id UUID NOT NULL REFERENCES providers(id),
    priority INTEGER NOT NULL CHECK (priority >= 0),
    PRIMARY KEY (policy_id, provider_id),
    UNIQUE (policy_id, priority)
);
CREATE TABLE provider_health_records (
    id UUID PRIMARY KEY,
    provider_id UUID NOT NULL REFERENCES providers(id),
    state VARCHAR(16) NOT NULL CHECK (state IN ('CLOSED', 'OPEN', 'HALF_OPEN')),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX provider_health_time_idx ON provider_health_records(provider_id, recorded_at DESC);
CREATE TABLE api_requests (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    policy_id UUID REFERENCES routing_policies(id),
    status VARCHAR(24) NOT NULL,
    latency_ms BIGINT CHECK (latency_ms >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX api_requests_user_time_idx ON api_requests(user_id, created_at DESC, id);
CREATE TABLE routing_attempts (
    id UUID PRIMARY KEY,
    request_id UUID NOT NULL REFERENCES api_requests(id),
    provider_id UUID NOT NULL REFERENCES providers(id),
    attempt_number INTEGER NOT NULL CHECK (attempt_number > 0),
    outcome VARCHAR(32) NOT NULL,
    reason VARCHAR(256),
    latency_ms BIGINT CHECK (latency_ms >= 0),
    UNIQUE (request_id, attempt_number)
);
CREATE TABLE token_usage (
    id UUID PRIMARY KEY,
    request_id UUID NOT NULL REFERENCES api_requests(id),
    model_id UUID NOT NULL REFERENCES models(id),
    input_tokens BIGINT NOT NULL CHECK (input_tokens >= 0),
    output_tokens BIGINT NOT NULL CHECK (output_tokens >= 0),
    estimated_cost NUMERIC(20, 10) NOT NULL CHECK (estimated_cost >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX token_usage_request_idx ON token_usage(request_id);
CREATE TABLE usage_budgets (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    monthly_limit NUMERIC(20, 8) NOT NULL CHECK (monthly_limit >= 0),
    UNIQUE (user_id)
);
CREATE TABLE rate_limit_configurations (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id),
    requests_per_minute INTEGER NOT NULL CHECK (requests_per_minute > 0),
    requests_per_hour INTEGER NOT NULL CHECK (requests_per_hour > 0),
    tokens_per_day BIGINT NOT NULL CHECK (tokens_per_day > 0)
);
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    actor_id UUID REFERENCES users(id),
    event_type VARCHAR(80) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

