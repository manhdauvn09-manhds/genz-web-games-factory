-- AETHERIA · 12 · Seed skills (4 active + 2 passive per character = 48 total)
-- Slots 1..4 = active, 5..6 = passive (per characters_skills.slot 1..6).
\connect aetheria

WITH ch AS (
  SELECT id, codename FROM characters
)
INSERT INTO skills (character_id, name, type, ap_cost, cooldown, effect, icon_url) VALUES
  -- ─── Aevra ───
  ((SELECT id FROM ch WHERE codename='aevra'), 'Shardstep',     'active',  2, 1,
   '{"range":"5","tags":["teleport","strike"],"dmg":{"base":120,"scale":"atk*1.4"},"element":"aether"}'::jsonb, '/icons/skill/shardstep.svg'),
  ((SELECT id FROM ch WHERE codename='aevra'), 'Lattice Pulse', 'active',  1, 0,
   '{"range":"3","aoe":"cone2","dmg":{"base":60,"scale":"atk*0.8"},"status":"aether_surge","element":"aether"}'::jsonb,'/icons/skill/lattice_pulse.svg'),
  ((SELECT id FROM ch WHERE codename='aevra'), 'Phase Veil',    'active',  2, 3,
   '{"target":"self","buff":{"evasion":40,"turns":2}}'::jsonb,'/icons/skill/phase_veil.svg'),
  ((SELECT id FROM ch WHERE codename='aevra'), 'Aetherbreak',   'active',  3, 5,
   '{"range":"6","aoe":"line3","dmg":{"base":180,"scale":"atk*1.8"},"status":"stagger","element":"aether"}'::jsonb,'/icons/skill/aetherbreak.svg'),
  ((SELECT id FROM ch WHERE codename='aevra'), 'Shardlight',    'passive', 0, 0,
   '{"trigger":"on_kill","effect":{"ap":1}}'::jsonb,'/icons/skill/shardlight.svg'),
  ((SELECT id FROM ch WHERE codename='aevra'), 'Threadwalker',  'passive', 0, 0,
   '{"trigger":"on_move","effect":{"dmgReduction":10}}'::jsonb,'/icons/skill/threadwalker.svg'),

  -- ─── Kyo ───
  ((SELECT id FROM ch WHERE codename='kyo'),   'Stillpoint',    'active',  1, 2,
   '{"target":"self","stance":"parry","reflect":50,"turns":1}'::jsonb,'/icons/skill/stillpoint.svg'),
  ((SELECT id FROM ch WHERE codename='kyo'),   'Frostcut',      'active',  2, 0,
   '{"range":"1","dmg":{"base":140,"scale":"atk*1.6"},"status":"freeze","element":"frost"}'::jsonb,'/icons/skill/frostcut.svg'),
  ((SELECT id FROM ch WHERE codename='kyo'),   'Vow of Iron',   'active',  2, 3,
   '{"target":"ally","buff":{"def":40,"turns":2}}'::jsonb,'/icons/skill/vow_iron.svg'),
  ((SELECT id FROM ch WHERE codename='kyo'),   'Mountain Cleave','active', 3, 4,
   '{"range":"2","aoe":"cross","dmg":{"base":200,"scale":"atk*2.0"},"element":"frost"}'::jsonb,'/icons/skill/mountain_cleave.svg'),
  ((SELECT id FROM ch WHERE codename='kyo'),   'Unmoving',      'passive', 0, 0,
   '{"trigger":"on_hit","effect":{"knockbackImmune":true}}'::jsonb,'/icons/skill/unmoving.svg'),
  ((SELECT id FROM ch WHERE codename='kyo'),   'Last Breath',   'passive', 0, 0,
   '{"trigger":"hp_below_25","effect":{"defBuff":50}}'::jsonb,'/icons/skill/last_breath.svg'),

  -- ─── Lyra ───
  ((SELECT id FROM ch WHERE codename='lyra'),  'Tempest Sigil', 'active',  3, 4,
   '{"range":"5","aoe":"radius2","dmg":{"base":160,"scale":"focus*1.6"},"element":"sky","status":"stagger"}'::jsonb,'/icons/skill/tempest_sigil.svg'),
  ((SELECT id FROM ch WHERE codename='lyra'),  'Skybreak Bolt', 'active',  1, 0,
   '{"range":"6","dmg":{"base":80,"scale":"focus*1.0"},"element":"sky"}'::jsonb,'/icons/skill/skybreak.svg'),
  ((SELECT id FROM ch WHERE codename='lyra'),  'Wind Veil',     'active',  2, 3,
   '{"target":"party","buff":{"spd":20,"turns":2}}'::jsonb,'/icons/skill/wind_veil.svg'),
  ((SELECT id FROM ch WHERE codename='lyra'),  'Stormcall',     'active',  3, 6,
   '{"range":"any","aoe":"radius3","dmg":{"base":260,"scale":"focus*2.4"},"element":"sky"}'::jsonb,'/icons/skill/stormcall.svg'),
  ((SELECT id FROM ch WHERE codename='lyra'),  'Static Charge', 'passive', 0, 0,
   '{"trigger":"every_turn","effect":{"chainDmgChance":25}}'::jsonb,'/icons/skill/static_charge.svg'),
  ((SELECT id FROM ch WHERE codename='lyra'),  'Cumulus',       'passive', 0, 0,
   '{"trigger":"on_kill","effect":{"focus":10,"turns":3}}'::jsonb,'/icons/skill/cumulus.svg'),

  -- ─── Brann ───
  ((SELECT id FROM ch WHERE codename='brann'), 'Bulwark',       'active',  2, 3,
   '{"target":"party","shield":120,"turns":2}'::jsonb,'/icons/skill/bulwark.svg'),
  ((SELECT id FROM ch WHERE codename='brann'), 'Rootlash',      'active',  1, 0,
   '{"range":"2","dmg":{"base":110,"scale":"atk*1.2"},"status":"root","element":"verdant"}'::jsonb,'/icons/skill/rootlash.svg'),
  ((SELECT id FROM ch WHERE codename='brann'), 'Stoneskin',     'active',  2, 4,
   '{"target":"self","buff":{"def":80,"turns":3}}'::jsonb,'/icons/skill/stoneskin.svg'),
  ((SELECT id FROM ch WHERE codename='brann'), 'Earthshatter',  'active',  3, 5,
   '{"range":"3","aoe":"radius2","dmg":{"base":220,"scale":"atk*2.2"},"element":"verdant"}'::jsonb,'/icons/skill/earthshatter.svg'),
  ((SELECT id FROM ch WHERE codename='brann'), 'Taproot',       'passive', 0, 0,
   '{"trigger":"start_of_turn","effect":{"hpRegen":40}}'::jsonb,'/icons/skill/taproot.svg'),
  ((SELECT id FROM ch WHERE codename='brann'), 'Hold the Line', 'passive', 0, 0,
   '{"trigger":"ally_targeted","effect":{"intercept":50}}'::jsonb,'/icons/skill/hold_line.svg'),

  -- ─── Mira ───
  ((SELECT id FROM ch WHERE codename='mira'),  'Verdant Pact',  'active',  2, 3,
   '{"target":"party","heal":{"base":150,"scale":"focus*1.5"},"status":"regen"}'::jsonb,'/icons/skill/verdant_pact.svg'),
  ((SELECT id FROM ch WHERE codename='mira'),  'Mend',          'active',  1, 0,
   '{"target":"ally","heal":{"base":100,"scale":"focus*1.2"}}'::jsonb,'/icons/skill/mend.svg'),
  ((SELECT id FROM ch WHERE codename='mira'),  'Cleanse',       'active',  1, 2,
   '{"target":"ally","cleanse":["burn","poison","freeze"]}'::jsonb,'/icons/skill/cleanse.svg'),
  ((SELECT id FROM ch WHERE codename='mira'),  'Bloom Burst',   'active',  3, 5,
   '{"target":"party","heal":{"base":260,"scale":"focus*2.0"},"buff":{"def":20,"turns":2}}'::jsonb,'/icons/skill/bloom_burst.svg'),
  ((SELECT id FROM ch WHERE codename='mira'),  'Living Wreath', 'passive', 0, 0,
   '{"trigger":"start_of_turn","effect":{"partyHpRegen":15}}'::jsonb,'/icons/skill/living_wreath.svg'),
  ((SELECT id FROM ch WHERE codename='mira'),  'Promise Kept',  'passive', 0, 0,
   '{"trigger":"ally_below_25hp","effect":{"autoHeal":80}}'::jsonb,'/icons/skill/promise_kept.svg'),

  -- ─── Vex ───
  ((SELECT id FROM ch WHERE codename='vex'),   'Voidstep',      'active',  1, 1,
   '{"range":"4","tags":["teleport","strike"],"dmg":{"base":160,"scale":"atk*1.6"},"element":"void"}'::jsonb,'/icons/skill/voidstep.svg'),
  ((SELECT id FROM ch WHERE codename='vex'),   'Shadow Mark',   'active',  1, 2,
   '{"target":"enemy","mark":true,"turns":3}'::jsonb,'/icons/skill/shadow_mark.svg'),
  ((SELECT id FROM ch WHERE codename='vex'),   'Eclipse Blade', 'active',  2, 3,
   '{"range":"1","dmg":{"base":210,"scale":"atk*2.0"},"crit":"+30"}'::jsonb,'/icons/skill/eclipse_blade.svg'),
  ((SELECT id FROM ch WHERE codename='vex'),   'Final Cut',     'active',  3, 6,
   '{"range":"1","dmg":{"base":380,"scale":"atk*3.0"},"condition":"target_below_50hp"}'::jsonb,'/icons/skill/final_cut.svg'),
  ((SELECT id FROM ch WHERE codename='vex'),   'Vanish',        'passive', 0, 0,
   '{"trigger":"after_kill","effect":{"stealth":true,"turns":1}}'::jsonb,'/icons/skill/vanish.svg'),
  ((SELECT id FROM ch WHERE codename='vex'),   'Bloodthrill',   'passive', 0, 0,
   '{"trigger":"on_crit","effect":{"ap":1}}'::jsonb,'/icons/skill/bloodthrill.svg'),

  -- ─── Solen ───
  ((SELECT id FROM ch WHERE codename='solen'), 'Daybreak',      'active',  2, 3,
   '{"target":"party","buff":{"atk":30,"focus":20,"turns":3}}'::jsonb,'/icons/skill/daybreak.svg'),
  ((SELECT id FROM ch WHERE codename='solen'), 'Sunbeam',       'active',  1, 0,
   '{"range":"5","dmg":{"base":90,"scale":"focus*1.1"},"element":"ember"}'::jsonb,'/icons/skill/sunbeam.svg'),
  ((SELECT id FROM ch WHERE codename='solen'), 'Auspice',       'active',  2, 4,
   '{"target":"ally","prophecy":"next_action_crit"}'::jsonb,'/icons/skill/auspice.svg'),
  ((SELECT id FROM ch WHERE codename='solen'), 'Solar Forge',   'active',  3, 5,
   '{"target":"party","heal":{"base":180,"scale":"focus*1.5"},"buff":{"shield":120,"turns":2}}'::jsonb,'/icons/skill/solar_forge.svg'),
  ((SELECT id FROM ch WHERE codename='solen'), 'Firstlight',    'passive', 0, 0,
   '{"trigger":"first_turn","effect":{"partyAp":1}}'::jsonb,'/icons/skill/firstlight.svg'),
  ((SELECT id FROM ch WHERE codename='solen'), 'Reading',       'passive', 0, 0,
   '{"trigger":"on_battle_start","effect":{"reveal":"enemy_buffs"}}'::jsonb,'/icons/skill/reading.svg'),

  -- ─── Null ───
  ((SELECT id FROM ch WHERE codename='null'),  'Entropy',       'active',  3, 5,
   '{"range":"6","aoe":"radius3","dmg":{"base":240,"scale":"atk*1.8+focus*1.2"},"randomStatus":["burn","freeze","poison","stagger"]}'::jsonb,'/icons/skill/entropy.svg'),
  ((SELECT id FROM ch WHERE codename='null'),  'Null Field',    'active',  2, 3,
   '{"target":"area","aoe":"radius2","disable":["enemyBuffs"],"turns":2}'::jsonb,'/icons/skill/null_field.svg'),
  ((SELECT id FROM ch WHERE codename='null'),  'Inversion',     'active',  2, 4,
   '{"target":"enemy","invert":["atk","def"],"turns":2}'::jsonb,'/icons/skill/inversion.svg'),
  ((SELECT id FROM ch WHERE codename='null'),  'Decohere',      'active',  3, 6,
   '{"target":"enemy","dispel":true,"dmg":{"base":300,"scale":"focus*2.4"}}'::jsonb,'/icons/skill/decohere.svg'),
  ((SELECT id FROM ch WHERE codename='null'),  'Off-Pattern',   'passive', 0, 0,
   '{"trigger":"on_hit","effect":{"randomElementResist":40}}'::jsonb,'/icons/skill/off_pattern.svg'),
  ((SELECT id FROM ch WHERE codename='null'),  'Anomaly',       'passive', 0, 0,
   '{"trigger":"every_3_turns","effect":{"freeAction":true}}'::jsonb,'/icons/skill/anomaly.svg')
ON CONFLICT DO NOTHING;

-- Slot the skills 1..6 per character (active first, passive last) by insertion order
INSERT INTO character_skills (character_id, skill_id, slot)
SELECT
  s.character_id,
  s.id AS skill_id,
  ROW_NUMBER() OVER (PARTITION BY s.character_id
                     ORDER BY (CASE WHEN s.type='active' THEN 0 ELSE 1 END), s.id) AS slot
FROM skills s
ON CONFLICT (character_id, slot) DO NOTHING;
