-- AETHERIA · 15 · Seed quests (daily/weekly/seasonal/story samples)
\connect aetheria

INSERT INTO quests (codename, type, title, description, requirements, rewards) VALUES
  -- Story unlock quests (referenced by characters' unlock_requirement)
  ('q_kyo_unlock',   'story', 'Stillpoint',
   'Defeat the Bladewraiths beneath the Verdant Reach to free the vow-bound monk Kyo.',
   '{"defeat":{"enemyCodename":"bladewraith","count":3},"levelMin":11}'::jsonb,
   '{"unlockCharacter":"kyo","items":[{"itemId":"cur_aether","qty":50}]}'::jsonb),
  ('q_lyra_unlock',  'story', 'The Wind That Spoke',
   'Climb the Whisperreach and answer the storm''s riddle.',
   '{"clearLevel":18,"discoveryAtLevel":{"level":18,"min":50}}'::jsonb,
   '{"unlockCharacter":"lyra"}'::jsonb),
  ('q_brann_unlock', 'story', 'Roots of the World',
   'Tend the World-Sapling for ten in-game minutes; survive the bloomstorm.',
   '{"clearLevel":25,"survive":{"seconds":600}}'::jsonb,
   '{"unlockCharacter":"brann"}'::jsonb),
  ('q_mira_unlock',  'story', 'Verdant Pact',
   'Save 5 fallen allies in a single run.',
   '{"reviveAlliesInRun":5,"levelMin":32}'::jsonb,
   '{"unlockCharacter":"mira"}'::jsonb),

  -- Daily quests
  ('q_daily_combat', 'daily', 'Daily: Wager of Blades',
   'Win 3 combat encounters today.',
   '{"win":{"levelType":"combat","count":3}}'::jsonb,
   '{"xp":600,"gold":500,"items":[{"itemId":"cur_aether","qty":15}]}'::jsonb),
  ('q_daily_explore','daily', 'Daily: Cartographer',
   'Discover 2 hidden tiles today.',
   '{"discoveryHidden":2}'::jsonb,
   '{"xp":400,"gold":350,"items":[{"itemId":"con_minor_potion","qty":3}]}'::jsonb),
  ('q_daily_pvp',    'daily', 'Daily: Skirmisher',
   'Play 3 PvP matches (any outcome).',
   '{"pvpMatches":3}'::jsonb,
   '{"xp":700,"gold":400,"items":[{"itemId":"cur_aether","qty":20}]}'::jsonb),

  -- Weekly quests
  ('q_weekly_realm', 'weekly', 'Weekly: Realm Walker',
   'Clear 5 levels in any single realm this week.',
   '{"clearAnyRealm":{"count":5}}'::jsonb,
   '{"xp":4000,"gold":3000,"items":[{"itemId":"cur_aether","qty":150}]}'::jsonb),
  ('q_weekly_raid',  'weekly', 'Weekly: Co-op Raid',
   'Complete one 3-player raid this week.',
   '{"raidComplete":1}'::jsonb,
   '{"xp":5000,"gold":3500,"items":[{"itemId":"mat_ember_core","qty":5},{"itemId":"cur_aether","qty":250}]}'::jsonb),

  -- Seasonal quest
  ('q_season_mythic','seasonal', 'Season: Reach Mythic',
   'Climb to Mythic in any PvP mode this season.',
   '{"pvpRank":"mythic"}'::jsonb,
   '{"xp":40000,"gold":30000,"items":[{"itemId":"rel_aether_core","qty":1},{"itemId":"cur_aether","qty":1500}]}'::jsonb)
ON CONFLICT (codename) DO NOTHING;
