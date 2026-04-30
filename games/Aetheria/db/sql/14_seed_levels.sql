-- AETHERIA · 14 · Seed levels (100 total)
-- Strategy: 10 hand-designed signature levels with rich JSONB; remaining 90 generated
-- procedurally with deterministic, realm-themed templates so the framework is exercised
-- end-to-end. Designers can later upsert any level by `level_number` to flesh it out.
\connect aetheria

-- ─── 1. Signature levels (hand-designed) ───
INSERT INTO levels (realm_id, level_number, name, type, map, encounter, rewards, difficulty, min_account_level, discovery_secrets) VALUES
  -- L1: tutorial story
  ((SELECT id FROM realms WHERE name='Verdant Reach'), 1, 'The Bloom Awakens', 'story',
   '{"width":6,"height":8,"tiles":[{"q":0,"r":0,"terrain":"grass","elev":0},{"q":3,"r":4,"terrain":"bloom","elev":1,"fx":"healing"}],"spawns":{"party":[{"q":0,"r":0}],"enemies":[{"q":4,"r":5}]},"exits":[{"q":5,"r":7,"to":"L2"}]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"husk_sapling","q":4,"r":5,"hp":80,"atk":10,"ai":"basic"}]}],"objective":"defeat_all"}'::jsonb,
   '{"xp":150,"gold":100,"items":[{"itemId":"con_minor_potion","qty":2}],"firstClearBonus":{"items":[{"itemId":"wpn_starter_blade","qty":1}]}}'::jsonb,
   1, 1,
   '{"hidden":[{"q":1,"r":2,"reveal":"map_fragment_1"}]}'::jsonb),

  -- L8: mid-realm combat with elemental tile play
  ((SELECT id FROM realms WHERE name='Verdant Reach'), 8, 'The Singing Glade', 'combat',
   '{"width":6,"height":8,"tiles":[{"q":2,"r":3,"terrain":"verdant_node","elev":1,"fx":"resonance_verdant"},{"q":4,"r":5,"terrain":"verdant_node","elev":1,"fx":"resonance_verdant"}],"spawns":{"party":[{"q":0,"r":0},{"q":1,"r":1},{"q":0,"r":2}],"enemies":[{"q":5,"r":6},{"q":4,"r":7},{"q":5,"r":4}]},"exits":[{"q":5,"r":7,"to":"L9"}]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"thornkin_warrior","q":5,"r":6,"hp":260,"atk":42,"ai":"flank"},{"codename":"thornkin_warrior","q":4,"r":7,"hp":260,"atk":42,"ai":"flank"}]},{"enemies":[{"codename":"verdant_caster","q":5,"r":4,"hp":180,"atk":30,"focus":50,"ai":"caster"}]}],"objective":"survive_2_waves"}'::jsonb,
   '{"xp":420,"gold":300,"items":[{"itemId":"mat_verdant_seed","qty":3}]}'::jsonb,
   3, 6,
   '{"hidden":[{"q":3,"r":1,"reveal":"lore_glade_song"}]}'::jsonb),

  -- L16: realm-1 boss
  ((SELECT id FROM realms WHERE name='Verdant Reach'), 16, 'Heart of the Reach', 'boss',
   '{"width":8,"height":8,"tiles":[{"q":4,"r":4,"terrain":"shrine","elev":2,"fx":"buff_party"},{"q":2,"r":6,"terrain":"thorn","elev":0,"fx":"dmg_step"}],"spawns":{"party":[{"q":0,"r":0},{"q":0,"r":1},{"q":1,"r":0}],"enemies":[{"q":4,"r":5}]},"exits":[]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"verdant_keeper","q":4,"r":5,"hp":3200,"atk":110,"def":80,"ai":"boss","phases":[{"hpPct":75,"add":"thornkin_warrior x2"},{"hpPct":40,"transformTo":"verdant_keeper_enraged"}]}]}],"objective":"defeat_boss","timeLimit":20}'::jsonb,
   '{"xp":1500,"gold":1200,"items":[{"itemId":"mat_verdant_seed","qty":10},{"itemId":"arm_oakmail","qty":1}],"firstClearBonus":{"items":[{"itemId":"cur_aether","qty":50}],"unlockShard":"shard_verdant"}}'::jsonb,
   5, 12,
   '{"hidden":[{"q":7,"r":7,"reveal":"realm_2_gate"}]}'::jsonb),

  -- L17: Ember Wastes intro
  ((SELECT id FROM realms WHERE name='Ember Wastes'), 17, 'Ash Gate', 'story',
   '{"width":6,"height":8,"tiles":[{"q":3,"r":4,"terrain":"lava_tide","elev":0,"fx":"dmg_step_burn"}],"spawns":{"party":[{"q":0,"r":0}],"enemies":[]},"exits":[{"q":5,"r":7,"to":"L18"}]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"ash_walker","q":3,"r":3,"hp":300,"atk":60,"ai":"basic"}]}],"objective":"defeat_all","environmentalHazards":["lava_tide_wave_at_t5"]}'::jsonb,
   '{"xp":600,"gold":420,"items":[{"itemId":"mat_ember_core","qty":2}]}'::jsonb,
   4, 13, NULL),

  -- L32: Ember Wastes boss
  ((SELECT id FROM realms WHERE name='Ember Wastes'), 32, 'The Forge Tyrant', 'boss',
   '{"width":8,"height":8,"tiles":[{"q":3,"r":3,"terrain":"forge","elev":0,"fx":"buff_atk_enemy"},{"q":5,"r":5,"terrain":"forge","elev":0,"fx":"buff_atk_enemy"}],"spawns":{"party":[{"q":0,"r":0},{"q":0,"r":1},{"q":1,"r":0}],"enemies":[{"q":4,"r":4}]},"exits":[]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"forge_tyrant","q":4,"r":4,"hp":6400,"atk":160,"def":100,"ai":"boss","phases":[{"hpPct":60,"summon":"forge_acolyte x3"},{"hpPct":25,"buff":"infernal_overdrive"}]}]}],"objective":"defeat_boss"}'::jsonb,
   '{"xp":3200,"gold":2400,"items":[{"itemId":"wpn_emberfang","qty":1},{"itemId":"mat_ember_core","qty":15}],"firstClearBonus":{"unlockShard":"shard_ember"}}'::jsonb,
   6, 28, NULL),

  -- L50: mid-Tideglass puzzle
  ((SELECT id FROM realms WHERE name='Tideglass'), 50, 'The Drowning Choir', 'puzzle',
   '{"width":8,"height":8,"tiles":[{"q":2,"r":2,"terrain":"glyph","elev":0,"fx":"puzzle_glyph_a"},{"q":5,"r":5,"terrain":"glyph","elev":0,"fx":"puzzle_glyph_b"},{"q":4,"r":3,"terrain":"glyph","elev":0,"fx":"puzzle_glyph_c"}],"spawns":{"party":[{"q":0,"r":0},{"q":0,"r":1}],"enemies":[]},"exits":[{"q":7,"r":7,"to":"L51"}]}'::jsonb,
   '{"waves":[],"objective":"solve_glyph_sequence","glyphs":["a","c","b"],"timeLimit":15,"failurePenalty":"summon_leviathan_minor"}'::jsonb,
   '{"xp":2400,"gold":1800,"items":[{"itemId":"rel_focus_lens","qty":1}]}'::jsonb,
   5, 46,
   '{"hidden":[{"q":4,"r":4,"reveal":"lore_choir_song"}]}'::jsonb),

  -- L64: Tideglass boss
  ((SELECT id FROM realms WHERE name='Tideglass'), 64, 'Leviathan of Glass', 'boss',
   '{"width":10,"height":10,"tiles":[{"q":5,"r":5,"terrain":"deep","elev":-1,"fx":"crush"}],"spawns":{"party":[{"q":0,"r":0},{"q":0,"r":1},{"q":1,"r":0}],"enemies":[{"q":5,"r":5}]},"exits":[]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"leviathan_glass","q":5,"r":5,"hp":12000,"atk":240,"def":140,"ai":"boss_leviathan","phases":[{"hpPct":70,"flood":"+2_water_tiles"},{"hpPct":35,"summon":"glass_shard x4"}]}]}],"objective":"defeat_boss"}'::jsonb,
   '{"xp":6800,"gold":5200,"items":[{"itemId":"wpn_frostsong","qty":1}],"firstClearBonus":{"unlockShard":"shard_tide"}}'::jsonb,
   7, 60, NULL),

  -- L80: Skyfall Vault boss
  ((SELECT id FROM realms WHERE name='Skyfall Vault'), 80, 'The Inverted Throne', 'boss',
   '{"width":10,"height":10,"tiles":[{"q":5,"r":5,"terrain":"throne","elev":3,"fx":"gravity_invert"}],"spawns":{"party":[{"q":0,"r":0},{"q":0,"r":1},{"q":1,"r":0}],"enemies":[{"q":5,"r":5}]},"exits":[]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"sky_sovereign","q":5,"r":5,"hp":18000,"atk":300,"def":180,"ai":"boss_sky","mechanics":["gravity_flip_every_3t","wind_shear_t8"]}]}],"objective":"defeat_boss","timeLimit":25}'::jsonb,
   '{"xp":12000,"gold":9000,"items":[{"itemId":"arm_skyweave","qty":1}],"firstClearBonus":{"unlockShard":"shard_sky","unlockCharacter":"solen"}}'::jsonb,
   8, 76, NULL),

  -- L96: Voidmaw final boss of campaign
  ((SELECT id FROM realms WHERE name='Voidmaw'), 96, 'The Wound at the Centre', 'boss',
   '{"width":12,"height":12,"tiles":[{"q":6,"r":6,"terrain":"void","elev":0,"fx":"reality_glitch"}],"spawns":{"party":[{"q":0,"r":0},{"q":1,"r":0},{"q":0,"r":1},{"q":1,"r":1}],"enemies":[{"q":6,"r":6}]},"exits":[{"q":11,"r":11,"to":"L97"}]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"void_avatar","q":6,"r":6,"hp":36000,"atk":420,"def":260,"ai":"boss_void","phases":[{"hpPct":75,"reality_glitch":"swap_party_pos"},{"hpPct":50,"summon":"void_echo x4"},{"hpPct":20,"transformTo":"void_avatar_unbound"}]}]}],"objective":"defeat_boss","timeLimit":30}'::jsonb,
   '{"xp":24000,"gold":18000,"items":[{"itemId":"wpn_void_reaver","qty":1},{"itemId":"mat_void_sliver","qty":50}],"firstClearBonus":{"unlockShard":"shard_void","cosmetic":"title_aetherbound","unlockEnding":"campaign"}}'::jsonb,
   9, 92, NULL),

  -- L100: Aether Rift secret final
  ((SELECT id FROM realms WHERE name='Aether Rift'), 100, 'The Unwoven', 'rift',
   '{"width":12,"height":12,"tiles":[{"q":6,"r":6,"terrain":"rift_core","elev":0,"fx":"random_each_turn"}],"spawns":{"party":[{"q":0,"r":0},{"q":1,"r":0},{"q":0,"r":1},{"q":1,"r":1}],"enemies":[{"q":6,"r":6}]},"exits":[]}'::jsonb,
   '{"waves":[{"enemies":[{"codename":"unwoven","q":6,"r":6,"hp":80000,"atk":640,"def":380,"focus":640,"ai":"boss_secret","mechanics":["mirror_every_5t","entropy_pulse","force_dispel"]}]}],"objective":"defeat_boss","timeLimit":40,"requirements":["all_shards","null_unlocked"]}'::jsonb,
   '{"xp":80000,"gold":60000,"items":[{"itemId":"cur_aether","qty":2000},{"itemId":"mat_void_sliver","qty":100}],"firstClearBonus":{"cosmetic":"title_unwoven","unlockEnding":"true"}}'::jsonb,
   10, 96,
   '{"hidden":[{"q":11,"r":11,"reveal":"new_game_plus_unlock"}]}'::jsonb)
ON CONFLICT (level_number) DO NOTHING;

-- ─── 2. Procedural levels for the remaining 90 slots ───
-- Realm bands: 1–16 verdant, 17–32 ember, 33–48 frost, 49–64 tide, 65–80 sky, 81–96 void, 97–100 rift.
-- Pattern within band: 1=story, 16=boss, 8=puzzle/treasure; rest cycle combat/treasure/puzzle/hidden.
INSERT INTO levels (realm_id, level_number, name, type, map, encounter, rewards, difficulty, min_account_level)
SELECT
  r.id AS realm_id,
  n   AS level_number,
  -- Themed name: "{Realm}: Stage {n}"
  format('%s · Stage %s', r.name, n) AS name,
  CASE
    WHEN n IN (1,17,33,49,65,81)              THEN 'story'
    WHEN n IN (16,32,48,64,80,96)             THEN 'boss'
    WHEN n IN (8,24,40,56,72,88)              THEN 'puzzle'
    WHEN (n % 4) = 0                          THEN 'treasure'
    WHEN (n % 7) = 0                          THEN 'hidden'
    WHEN n BETWEEN 97 AND 100                 THEN 'rift'
    ELSE 'combat'
  END AS type,
  jsonb_build_object(
    'width', 6 + ((n / 20)::INT),
    'height', 8 + ((n / 25)::INT),
    'tiles', jsonb_build_array(
      jsonb_build_object('q',2,'r',3,'terrain',lower(r.theme),'elev',0)),
    'spawns', jsonb_build_object(
      'party',  jsonb_build_array(jsonb_build_object('q',0,'r',0)),
      'enemies',jsonb_build_array(jsonb_build_object('q',4,'r',5))),
    'exits', CASE WHEN n < 100
                  THEN jsonb_build_array(jsonb_build_object('q',5,'r',7,'to', format('L%s', n+1)))
                  ELSE '[]'::jsonb END
  ) AS map,
  jsonb_build_object(
    'waves', jsonb_build_array(
      jsonb_build_object('enemies', jsonb_build_array(
        jsonb_build_object(
          'codename', lower(replace(r.name,' ','_'))||'_minion',
          'q',4,'r',5,
          'hp',  100 + n * 25,
          'atk', 12  + n * 4,
          'def', 8   + n * 3,
          'ai','basic')))),
    'objective','defeat_all'
  ) AS encounter,
  jsonb_build_object(
    'xp',   100 + n * 30,
    'gold', 80  + n * 25,
    'items', jsonb_build_array(
      jsonb_build_object('itemId','con_minor_potion','qty', 1 + (n / 10))),
    'firstClearBonus', jsonb_build_object('aether', GREATEST(1, n / 10))
  ) AS rewards,
  GREATEST(1, LEAST(10, 1 + n / 12)) AS difficulty,
  GREATEST(1, n - 4) AS min_account_level
FROM generate_series(1, 100) AS n
JOIN realms r
  ON r.name = CASE
                WHEN n BETWEEN 1   AND 16 THEN 'Verdant Reach'
                WHEN n BETWEEN 17  AND 32 THEN 'Ember Wastes'
                WHEN n BETWEEN 33  AND 48 THEN 'Frostspire'
                WHEN n BETWEEN 49  AND 64 THEN 'Tideglass'
                WHEN n BETWEEN 65  AND 80 THEN 'Skyfall Vault'
                WHEN n BETWEEN 81  AND 96 THEN 'Voidmaw'
                ELSE 'Aether Rift'
              END
WHERE NOT EXISTS (SELECT 1 FROM levels l WHERE l.level_number = n);
