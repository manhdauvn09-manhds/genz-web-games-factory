-- AETHERIA · 16 · Seed battle pass season + initial leaderboards stub
\connect aetheria

-- Season 1: 12-week running window starting first day of current month
INSERT INTO battle_pass_seasons (name, starts_at, ends_at, tracks)
SELECT
  'Season 1 — Bloom of the Aether',
  date_trunc('month', now())::timestamptz,
  (date_trunc('month', now()) + INTERVAL '12 weeks')::timestamptz,
  jsonb_build_object(
    'free', jsonb_build_array(
      jsonb_build_object('tier',1, 'reward', jsonb_build_object('itemId','cur_gold','qty',500)),
      jsonb_build_object('tier',2, 'reward', jsonb_build_object('itemId','con_minor_potion','qty',3)),
      jsonb_build_object('tier',5, 'reward', jsonb_build_object('itemId','mat_verdant_seed','qty',10)),
      jsonb_build_object('tier',10,'reward', jsonb_build_object('itemId','cur_aether','qty',100)),
      jsonb_build_object('tier',20,'reward', jsonb_build_object('itemId','wpn_emberfang','qty',1)),
      jsonb_build_object('tier',30,'reward', jsonb_build_object('itemId','arm_glacier_plate','qty',1)),
      jsonb_build_object('tier',50,'reward', jsonb_build_object('itemId','rel_warmark','qty',1))
    ),
    'premium', jsonb_build_array(
      jsonb_build_object('tier',1, 'reward', jsonb_build_object('itemId','cur_aether','qty',200)),
      jsonb_build_object('tier',5, 'reward', jsonb_build_object('itemId','skin_aevra_starlit','qty',1)),
      jsonb_build_object('tier',15,'reward', jsonb_build_object('itemId','mat_ember_core','qty',20)),
      jsonb_build_object('tier',25,'reward', jsonb_build_object('itemId','wpn_aether_lance','qty',1)),
      jsonb_build_object('tier',40,'reward', jsonb_build_object('itemId','arm_skyweave','qty',1)),
      jsonb_build_object('tier',50,'reward', jsonb_build_object('itemId','rel_aether_core','qty',1))
    )
  )
WHERE NOT EXISTS (
  SELECT 1 FROM battle_pass_seasons WHERE name = 'Season 1 — Bloom of the Aether'
);

-- Feature flags for ops control
INSERT INTO feature_flags (key, value) VALUES
  ('pvp.enabled',           '{"enabled":true}'::jsonb),
  ('raid.enabled',          '{"enabled":true,"maxParty":3}'::jsonb),
  ('shop.aether.enabled',   '{"enabled":true}'::jsonb),
  ('antiCheat.lockstep',    '{"enabled":true,"tickMs":250}'::jsonb),
  ('rateLimit.api',         '{"perMinute":120,"perDay":20000}'::jsonb)
ON CONFLICT (key) DO NOTHING;
