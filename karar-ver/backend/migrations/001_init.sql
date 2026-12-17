-- Karar Ver backend: initial schema.
-- No raw Google subject ids, refresh tokens or purchase tokens are ever stored:
-- only peppered HMAC-SHA-256 hashes.

CREATE TABLE users (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  google_sub_hash  text NOT NULL UNIQUE,
  created_at       timestamptz NOT NULL
);

CREATE TABLE refresh_tokens (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  family_id    uuid NOT NULL,
  token_hash   text NOT NULL UNIQUE,
  expires_at   timestamptz NOT NULL,
  revoked_at   timestamptz,
  replaced_by  uuid,
  created_at   timestamptz NOT NULL
);
CREATE INDEX refresh_tokens_family_idx ON refresh_tokens(family_id);
CREATE INDEX refresh_tokens_user_idx ON refresh_tokens(user_id);
CREATE INDEX refresh_tokens_expires_idx ON refresh_tokens(expires_at);

CREATE TABLE consents (
  user_id         uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  cloud_sync      boolean NOT NULL DEFAULT false,
  ai              boolean NOT NULL DEFAULT false,
  policy_version  text,
  updated_at      timestamptz NOT NULL
);

-- Append-only consent history (KVKK/GDPR accountability).
CREATE TABLE consent_events (
  id              bigserial PRIMARY KEY,
  user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  field           text NOT NULL CHECK (field IN ('cloudSync', 'ai')),
  value           boolean NOT NULL,
  policy_version  text NOT NULL,
  at              timestamptz NOT NULL
);
CREATE INDEX consent_events_user_idx ON consent_events(user_id, id);

CREATE SEQUENCE sync_seq AS bigint;

CREATE TABLE sync_docs (
  user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  collection  text NOT NULL CHECK (collection IN ('decisions', 'templates')),
  id          uuid NOT NULL,
  version     integer NOT NULL CHECK (version > 0),
  deleted     boolean NOT NULL,
  updated_at  timestamptz NOT NULL,
  key_id      text,
  iv          bytea,
  ciphertext  bytea,
  tag         bytea,
  seq         bigint NOT NULL DEFAULT nextval('sync_seq') UNIQUE,
  PRIMARY KEY (user_id, collection, id),
  CHECK ((deleted AND ciphertext IS NULL) OR (NOT deleted AND ciphertext IS NOT NULL AND iv IS NOT NULL AND tag IS NOT NULL AND key_id IS NOT NULL))
);
ALTER SEQUENCE sync_seq OWNED BY sync_docs.seq;
CREATE INDEX sync_docs_user_seq_idx ON sync_docs(user_id, seq);
CREATE INDEX sync_docs_tombstone_idx ON sync_docs(updated_at) WHERE deleted;

CREATE TABLE purchases (
  id                         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  purchase_token_hash        text NOT NULL UNIQUE,
  user_id                    uuid REFERENCES users(id) ON DELETE CASCADE,
  product_id                 text NOT NULL,
  state                      text NOT NULL CHECK (state IN ('active','grace','on_hold','paused','pending','canceled','expired')),
  expires_at                 timestamptz,
  auto_renewing              boolean NOT NULL DEFAULT false,
  acknowledged               boolean NOT NULL DEFAULT false,
  linked_purchase_token_hash text,
  superseded                 boolean NOT NULL DEFAULT false,
  test_purchase              boolean NOT NULL DEFAULT false,
  created_at                 timestamptz NOT NULL,
  updated_at                 timestamptz NOT NULL
);
CREATE INDEX purchases_user_idx ON purchases(user_id);

CREATE TABLE ai_usage (
  user_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  window_kind   text NOT NULL CHECK (window_kind IN ('minute', 'day')),
  window_start  timestamptz NOT NULL,
  count         integer NOT NULL,
  PRIMARY KEY (user_id, window_kind, window_start)
);
CREATE INDEX ai_usage_window_idx ON ai_usage(window_start);

-- Aggregated, anonymous product telemetry (no install ids, no user ids).
CREATE TABLE telemetry_daily (
  day          date NOT NULL,
  app_version  integer NOT NULL,
  name         text NOT NULL,
  props_key    text NOT NULL,
  count        bigint NOT NULL,
  PRIMARY KEY (day, app_version, name, props_key)
);

CREATE TABLE error_daily (
  day          date NOT NULL,
  app_version  integer NOT NULL,
  os_api       integer NOT NULL,
  error_type   text NOT NULL,
  stack_hash   text NOT NULL,
  screen       text NOT NULL,
  count        bigint NOT NULL,
  PRIMARY KEY (day, app_version, os_api, error_type, stack_hash, screen)
);

-- Security audit trail. details must never contain personal content.
CREATE TABLE security_events (
  id       bigserial PRIMARY KEY,
  type     text NOT NULL,
  user_id  uuid REFERENCES users(id) ON DELETE SET NULL,
  ip_hash  text,
  at       timestamptz NOT NULL,
  details  jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX security_events_at_idx ON security_events(at);
CREATE INDEX security_events_user_idx ON security_events(user_id);
