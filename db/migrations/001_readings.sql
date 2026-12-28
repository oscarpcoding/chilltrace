-- Sensor readings, and the rule that keeps the two chains apart (CHT-70).
-- Applied once by migrate.sh, in one transaction. Never edit this file after it's merged:
-- add a new one instead.

-- Postgres administrators ignore row-level security, so the tables belong to a role that
-- isn't one and can't log in (SR-20).
CREATE ROLE chilltrace_tables NOLOGIN NOSUPERUSER NOBYPASSRLS NOINHERIT;
-- Owns one function: looking up a single sensor before its chain is known.
CREATE ROLE chilltrace_lookup NOLOGIN NOSUPERUSER NOBYPASSRLS NOINHERIT;

CREATE SCHEMA chilltrace AUTHORIZATION chilltrace_tables;
SET ROLE chilltrace_tables;
SET search_path = chilltrace;

CREATE TABLE chains (
  id   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE
);

CREATE TABLE cafes (
  id       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chain_id uuid NOT NULL REFERENCES chains,
  name     text NOT NULL,
  UNIQUE (chain_id, id)
);

-- The two-column references mean a fridge can't be in one chain and its café in another.
CREATE TABLE fridges (
  id       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chain_id uuid NOT NULL,
  cafe_id  uuid NOT NULL,
  name     text NOT NULL,
  UNIQUE (chain_id, id),
  FOREIGN KEY (chain_id, cafe_id) REFERENCES cafes (chain_id, id)
);

CREATE TABLE partners (
  id     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name   text NOT NULL UNIQUE,
  active boolean NOT NULL DEFAULT true
);

CREATE TABLE sensors (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  partner_id  uuid NOT NULL REFERENCES partners,
  certificate text,          -- public. None means no reading can be accepted
  revoked_at  timestamptz    -- set means no reading can be accepted (SR-14)
);

-- ChillTrace holds this link. A sensor never says which fridge it's on (SR-11).
CREATE TABLE sensor_assignments (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sensor_id  uuid NOT NULL REFERENCES sensors,
  chain_id   uuid NOT NULL,
  fridge_id  uuid NOT NULL,
  started_at timestamptz NOT NULL DEFAULT now(),
  ended_at   timestamptz,
  FOREIGN KEY (chain_id, fridge_id) REFERENCES fridges (chain_id, id)
);
CREATE UNIQUE INDEX one_fridge_at_a_time ON sensor_assignments (sensor_id) WHERE ended_at IS NULL;

CREATE TABLE readings (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  chain_id       uuid NOT NULL,
  fridge_id      uuid NOT NULL,
  sensor_id      uuid NOT NULL REFERENCES sensors,
  counter        bigint NOT NULL CHECK (counter >= 0),
  taken_at       timestamptz NOT NULL CHECK (isfinite(taken_at)),
  received_at    timestamptz NOT NULL DEFAULT now(),
  temperature_c  numeric(6, 2) NOT NULL CHECK (temperature_c <> 'NaN'),
  signed_message bytea NOT NULL CHECK (octet_length(signed_message) <= 1000),  -- exactly what the sensor signed, kept as evidence
  signature      bytea NOT NULL CHECK (octet_length(signature) <= 200),
  -- Worked out by the database, so the app can't store a bad reading as a normal one.
  -- The numbers are AS-10's, in decisions.md.
  delayed        boolean NOT NULL GENERATED ALWAYS AS (received_at - taken_at > interval '2 minutes') STORED,
  clock_fault    boolean NOT NULL GENERATED ALWAYS AS (taken_at - received_at > interval '2 minutes') STORED,
  implausible    boolean NOT NULL GENERATED ALWAYS AS (temperature_c < -40 OR temperature_c > 60) STORED,
  UNIQUE (sensor_id, counter),    -- the same reading can't be stored twice (SR-13)
  FOREIGN KEY (chain_id, fridge_id) REFERENCES fridges (chain_id, id)
);
CREATE INDEX readings_by_fridge ON readings (fridge_id, received_at);

CREATE TABLE audit_events (
  id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  at       timestamptz NOT NULL DEFAULT now(),
  chain_id uuid REFERENCES chains,  -- none when a request is refused before its chain is known
  cafe_id  uuid,
  actor    text NOT NULL CHECK (length(actor) <= 100),
  event    text NOT NULL CHECK (length(event) <= 100),
  result   text NOT NULL CHECK (result IN ('allowed', 'refused')),
  detail   text CHECK (length(detail) <= 200),
  CHECK (cafe_id IS NULL OR chain_id IS NOT NULL),
  FOREIGN KEY (chain_id, cafe_id) REFERENCES cafes (chain_id, id)
);

-- The chain the back-end set for this transaction. None set means no rows match.
CREATE FUNCTION current_chain() RETURNS uuid LANGUAGE sql STABLE
  RETURN nullif(current_setting('chilltrace.chain_id', true), '')::uuid;
REVOKE EXECUTE ON FUNCTION current_chain() FROM PUBLIC;

-- FORCE applies the rules to the tables' owner too. A table with no rule for a login
-- returns nothing to it.
ALTER TABLE chains             ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE cafes              ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE fridges            ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE partners           ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE sensors            ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE sensor_assignments ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE readings           ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;
ALTER TABLE audit_events       ENABLE ROW LEVEL SECURITY, FORCE ROW LEVEL SECURITY;

CREATE POLICY own_chain ON chains             FOR SELECT TO chilltrace_app USING (id = current_chain());
CREATE POLICY own_chain ON cafes              FOR SELECT TO chilltrace_app USING (chain_id = current_chain());
CREATE POLICY own_chain ON fridges            FOR SELECT TO chilltrace_app USING (chain_id = current_chain());
CREATE POLICY own_chain ON sensor_assignments FOR SELECT TO chilltrace_app USING (chain_id = current_chain());
CREATE POLICY own_chain ON readings           FOR SELECT TO chilltrace_app USING (chain_id = current_chain());

CREATE POLICY add_own_chain ON audit_events FOR INSERT TO chilltrace_app
  WITH CHECK (chain_id IS NULL OR chain_id = current_chain());

-- What the back-end may do. No edit or delete on anything, so evidence is add-only (SR-18).
-- It can't choose a reading's received time or an audit entry's time, and can't read the audit log.
GRANT USAGE ON SCHEMA chilltrace TO chilltrace_app, chilltrace_lookup;
GRANT EXECUTE ON FUNCTION current_chain() TO chilltrace_app;
GRANT SELECT ON chains, cafes, fridges, sensor_assignments, readings TO chilltrace_app;
GRANT INSERT (chain_id, fridge_id, sensor_id, counter, taken_at, temperature_c, signed_message, signature)
  ON readings TO chilltrace_app;
GRANT INSERT (chain_id, cafe_id, actor, event, result, detail) ON audit_events TO chilltrace_app;

-- A reading arrives before we know its chain, so this one lookup works across chains. It
-- answers for one sensor ID at a time. The back-end can't read the sensor register itself.
GRANT SELECT ON partners, sensors, sensor_assignments, fridges TO chilltrace_lookup;
CREATE POLICY lookup ON partners           FOR SELECT TO chilltrace_lookup USING (true);
CREATE POLICY lookup ON sensors            FOR SELECT TO chilltrace_lookup USING (true);
CREATE POLICY lookup ON sensor_assignments FOR SELECT TO chilltrace_lookup USING (true);
CREATE POLICY lookup ON fridges            FOR SELECT TO chilltrace_lookup USING (true);

CREATE FUNCTION find_sensor(wanted uuid)
  RETURNS TABLE (partner_id uuid, partner_active boolean, certificate text, revoked boolean,
                 chain_id uuid, cafe_id uuid, fridge_id uuid)
  LANGUAGE sql STABLE SECURITY DEFINER
  SET search_path = pg_catalog, pg_temp
AS $$
  SELECT s.partner_id, p.active, s.certificate, s.revoked_at IS NOT NULL, f.chain_id, f.cafe_id, f.id
  FROM chilltrace.sensors s
  JOIN chilltrace.partners p ON p.id = s.partner_id
  LEFT JOIN chilltrace.sensor_assignments a ON a.sensor_id = s.id AND a.ended_at IS NULL
  LEFT JOIN chilltrace.fridges f ON f.id = a.fridge_id
  WHERE s.id = wanted
$$;
REVOKE EXECUTE ON FUNCTION find_sensor(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION find_sensor(uuid) TO chilltrace_app;

-- Even if our code gets it wrong, a reading is stored only for the fridge its sensor is on
-- now, and never from a revoked sensor or a partner we've cut off (SR-14, SR-65).
CREATE POLICY add_own_chain ON readings FOR INSERT TO chilltrace_app WITH CHECK (
  chain_id = current_chain()
  AND EXISTS (
    SELECT FROM find_sensor(readings.sensor_id) s
    WHERE s.chain_id = readings.chain_id AND s.fridge_id = readings.fridge_id
      AND NOT s.revoked AND s.partner_active
  )
);

RESET ROLE;
RESET search_path;
ALTER FUNCTION chilltrace.find_sensor(uuid) OWNER TO chilltrace_lookup;
