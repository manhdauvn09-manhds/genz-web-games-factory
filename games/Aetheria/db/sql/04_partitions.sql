-- AETHERIA · 04 · Partition bootstrap
-- Creates a default + initial monthly partitions for `runs`, `chat_messages`, `audit_log`.
-- The app's `partition-rotator` BullMQ job creates next-month partitions every 1st.
\connect aetheria
SET client_min_messages = WARNING;

-- helper: build name like {parent}_y2026m05
CREATE OR REPLACE FUNCTION _ensure_monthly_partition(
  parent      TEXT,
  start_date  DATE
) RETURNS VOID AS $$
DECLARE
  end_date  DATE := (start_date + INTERVAL '1 month')::DATE;
  part_name TEXT := format('%s_y%sm%s',
                            parent,
                            to_char(start_date, 'YYYY'),
                            to_char(start_date, 'MM'));
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_class WHERE relname = part_name
  ) THEN
    EXECUTE format(
      'CREATE TABLE %I PARTITION OF %I FOR VALUES FROM (%L) TO (%L)',
      part_name, parent, start_date::timestamptz, end_date::timestamptz
    );
  END IF;
END$$ LANGUAGE plpgsql;

-- Default partitions: catch any data outside known month ranges
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'runs_default') THEN
    EXECUTE 'CREATE TABLE runs_default PARTITION OF runs DEFAULT';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'chat_messages_default') THEN
    EXECUTE 'CREATE TABLE chat_messages_default PARTITION OF chat_messages DEFAULT';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'audit_log_default') THEN
    EXECUTE 'CREATE TABLE audit_log_default PARTITION OF audit_log DEFAULT';
  END IF;
END$$;

-- Pre-create current + next 2 months of partitions (idempotent)
DO $$
DECLARE
  d DATE := date_trunc('month', now())::DATE;
BEGIN
  FOR i IN 0..2 LOOP
    PERFORM _ensure_monthly_partition('runs',          (d + (i * INTERVAL '1 month'))::DATE);
    PERFORM _ensure_monthly_partition('chat_messages', (d + (i * INTERVAL '1 month'))::DATE);
    PERFORM _ensure_monthly_partition('audit_log',     (d + (i * INTERVAL '1 month'))::DATE);
  END LOOP;
END$$;
