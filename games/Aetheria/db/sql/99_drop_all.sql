-- AETHERIA · 99 · DEV ONLY · drop the entire schema (irreversible).
-- Useful for `npm run db:reset` in local development.  NEVER run in prod.
\connect aetheria
SET client_min_messages = WARNING;

DO $$
DECLARE
  t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'transactions','shop_items',
    'leaderboards','mmr','pvp_match_players','pvp_matches',
    'chat_messages','friendships','guild_members','guilds',
    'battle_pass_progress','battle_pass_seasons',
    'user_quests','quests',
    'save_states','runs',
    'inventory','items',
    'levels','realms',
    'user_skills','user_characters','character_skills','skills','characters',
    'audit_log','feature_flags',
    'profiles','users'
  ] LOOP
    EXECUTE format('DROP TABLE IF EXISTS %I CASCADE', t);
  END LOOP;
END$$;

DROP FUNCTION IF EXISTS _ensure_monthly_partition(TEXT, DATE);
DROP FUNCTION IF EXISTS _touch_updated_at();
DROP FUNCTION IF EXISTS _normalize_friendship();
DROP FUNCTION IF EXISTS _check_single_leader();
