-- AETHERIA · 03 · Indexes
-- Aligned with section 3 of docs/02_DATABASE_DESIGN.md.
\connect aetheria
SET client_min_messages = WARNING;

-- users / profiles
CREATE INDEX IF NOT EXISTS users_status_idx        ON users (status) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS users_email_lower_idx   ON users (lower(email));
CREATE INDEX IF NOT EXISTS users_created_at_idx    ON users (created_at DESC);
CREATE INDEX IF NOT EXISTS profiles_acct_lvl_idx   ON profiles (account_level DESC);

-- characters / skills
CREATE INDEX IF NOT EXISTS skills_character_id_idx ON skills (character_id);

-- user_characters / user_skills
CREATE INDEX IF NOT EXISTS user_characters_user_idx ON user_characters (user_id);

-- inventory : the main hot key
CREATE INDEX IF NOT EXISTS inventory_user_idx       ON inventory (user_id);
CREATE INDEX IF NOT EXISTS inventory_user_item_idx  ON inventory (user_id, item_id);

-- levels
CREATE INDEX IF NOT EXISTS levels_realm_idx         ON levels (realm_id);
CREATE INDEX IF NOT EXISTS levels_type_idx          ON levels (type);
CREATE INDEX IF NOT EXISTS levels_minlvl_idx        ON levels (min_account_level);

-- runs : composite of hot reads (user_id, status), and per-level analytics
CREATE INDEX IF NOT EXISTS runs_user_status_idx     ON runs (user_id, status);
CREATE INDEX IF NOT EXISTS runs_level_idx           ON runs (level_id);
CREATE INDEX IF NOT EXISTS runs_started_brin        ON runs USING BRIN (started_at);

-- save_states already has unique(user_id, slot)
-- quests
CREATE INDEX IF NOT EXISTS user_quests_user_status_idx ON user_quests (user_id, status);
CREATE INDEX IF NOT EXISTS quests_type_idx             ON quests (type);

-- guilds
CREATE INDEX IF NOT EXISTS guild_members_user_idx ON guild_members (user_id);

-- friendships
CREATE INDEX IF NOT EXISTS friendships_friend_idx ON friendships (friend_id);

-- chat
CREATE INDEX IF NOT EXISTS chat_msg_channel_time_idx
  ON chat_messages (channel_type, channel_id, created_at DESC);
CREATE INDEX IF NOT EXISTS chat_msg_created_brin
  ON chat_messages USING BRIN (created_at);

-- pvp / mmr
CREATE INDEX IF NOT EXISTS pvp_matches_status_idx     ON pvp_matches (status);
CREATE INDEX IF NOT EXISTS pvp_matches_mode_start_idx ON pvp_matches (mode, started_at DESC);
CREATE INDEX IF NOT EXISTS pvp_match_players_user_idx ON pvp_match_players (user_id);
CREATE INDEX IF NOT EXISTS mmr_mode_score_idx         ON mmr (mode, mmr DESC);

-- shop / transactions
CREATE INDEX IF NOT EXISTS shop_items_currency_idx  ON shop_items (currency_type);
CREATE INDEX IF NOT EXISTS transactions_user_time_idx ON transactions (user_id, created_at DESC);

-- audit
CREATE INDEX IF NOT EXISTS audit_actor_time_idx ON audit_log (actor_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS audit_action_time_idx ON audit_log (action, created_at DESC);
CREATE INDEX IF NOT EXISTS audit_created_brin    ON audit_log USING BRIN (created_at);

-- leaderboards (daily snapshot)
CREATE INDEX IF NOT EXISTS leaderboard_mode_season_rank_idx
  ON leaderboards (mode, season_id, rank);

-- JSONB GIN: enable fast filtering on flexible payloads
CREATE INDEX IF NOT EXISTS levels_rewards_gin    ON levels USING GIN (rewards jsonb_path_ops);
CREATE INDEX IF NOT EXISTS quests_requirements_gin ON quests USING GIN (requirements jsonb_path_ops);
CREATE INDEX IF NOT EXISTS items_effect_gin      ON items  USING GIN (effect jsonb_path_ops);

-- Trigram for chat message moderation/search (FTS later)
CREATE INDEX IF NOT EXISTS chat_msg_content_trgm
  ON chat_messages USING GIN (content gin_trgm_ops);
