-- AETHERIA · 05 · Triggers (touch updated_at, friendship canonical order)
\connect aetheria
SET client_min_messages = WARNING;

-- updated_at touch helper
CREATE OR REPLACE FUNCTION _touch_updated_at() RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END$$ LANGUAGE plpgsql;

DO $$
DECLARE
  t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'users','profiles','characters','levels','mmr','feature_flags'
  ] LOOP
    EXECUTE format($f$
      DROP TRIGGER IF EXISTS trg_%1$s_touch ON %1$s;
      CREATE TRIGGER trg_%1$s_touch BEFORE UPDATE ON %1$s
        FOR EACH ROW EXECUTE FUNCTION _touch_updated_at();
    $f$, t);
  END LOOP;
END$$;

-- save_states: also touch on update
DROP TRIGGER IF EXISTS trg_save_states_touch ON save_states;
CREATE TRIGGER trg_save_states_touch BEFORE UPDATE ON save_states
  FOR EACH ROW EXECUTE FUNCTION _touch_updated_at();

-- canonicalize friendships so (a,b) and (b,a) cannot coexist
CREATE OR REPLACE FUNCTION _normalize_friendship() RETURNS TRIGGER AS $$
DECLARE
  swap BIGINT;
BEGIN
  IF NEW.user_id = NEW.friend_id THEN
    RAISE EXCEPTION 'A user cannot befriend themselves';
  END IF;
  IF NEW.user_id > NEW.friend_id THEN
    swap := NEW.user_id;
    NEW.user_id := NEW.friend_id;
    NEW.friend_id := swap;
  END IF;
  RETURN NEW;
END$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_friendship_canonical ON friendships;
CREATE TRIGGER trg_friendship_canonical BEFORE INSERT OR UPDATE ON friendships
  FOR EACH ROW EXECUTE FUNCTION _normalize_friendship();

-- guild_members: enforce only one leader per guild
CREATE OR REPLACE FUNCTION _check_single_leader() RETURNS TRIGGER AS $$
BEGIN
  IF NEW.role = 'leader' THEN
    IF EXISTS (
      SELECT 1 FROM guild_members
       WHERE guild_id = NEW.guild_id AND role = 'leader' AND user_id <> NEW.user_id
    ) THEN
      RAISE EXCEPTION 'Guild % already has a leader', NEW.guild_id;
    END IF;
  END IF;
  RETURN NEW;
END$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_guild_single_leader ON guild_members;
CREATE TRIGGER trg_guild_single_leader BEFORE INSERT OR UPDATE ON guild_members
  FOR EACH ROW EXECUTE FUNCTION _check_single_leader();
