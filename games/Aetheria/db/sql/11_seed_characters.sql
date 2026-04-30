-- AETHERIA · 11 · Seed characters (8 starter roster from guideline §5)
\connect aetheria

INSERT INTO characters (codename, name, class, role, base_stats, art_url, lore, unlock_requirement) VALUES
  ('aevra',  'Aevra the Shardborn',  'Aetherwalker', 'hybrid',
   '{"hp":520,"atk":78,"def":42,"spd":92,"focus":80,"element":"aether"}'::jsonb,
   '/art/chars/aevra.webp',
   'Born from a Shard fragment, Aevra walks the seam between worlds, slipping in and out of vision like a thought half-remembered.',
   '{"type":"default"}'::jsonb),

  ('kyo',    'Kyo of the Stillblade','Bladepriest',  'tank',
   '{"hp":760,"atk":62,"def":78,"spd":58,"focus":60,"element":"frost"}'::jsonb,
   '/art/chars/kyo.webp',
   'A vow-bound monk who turned grief into discipline. His parry-chain Stillpoint can deflect a god.',
   '{"type":"quest","level":11,"questCodename":"q_kyo_unlock"}'::jsonb),

  ('lyra',   'Lyra Tempestcaller',   'Stormcaller',  'dps',
   '{"hp":480,"atk":96,"def":34,"spd":72,"focus":92,"element":"sky"}'::jsonb,
   '/art/chars/lyra.webp',
   'She speaks the older grammar of the wind. Storms attend her arguments.',
   '{"type":"quest","level":18,"questCodename":"q_lyra_unlock"}'::jsonb),

  ('brann',  'Brann Earthwarden',    'Earthwarden',  'tank',
   '{"hp":880,"atk":58,"def":92,"spd":42,"focus":50,"element":"verdant"}'::jsonb,
   '/art/chars/brann.webp',
   'Carved a guardian out of root and stone — and the guardian, in turn, carved him.',
   '{"type":"quest","level":25,"questCodename":"q_brann_unlock"}'::jsonb),

  ('mira',   'Mira Lifebinder',      'Lifebinder',   'support',
   '{"hp":540,"atk":52,"def":48,"spd":68,"focus":98,"element":"verdant"}'::jsonb,
   '/art/chars/mira.webp',
   'She binds wounds with words and oaths. Her Verdant Pact has saved more raids than any blade.',
   '{"type":"quest","level":32,"questCodename":"q_mira_unlock"}'::jsonb),

  ('vex',    'Vex Shadowblade',      'Shadowblade',  'dps',
   '{"hp":460,"atk":108,"def":36,"spd":102,"focus":70,"element":"void"}'::jsonb,
   '/art/chars/vex.webp',
   'You only see Vex once. After that, you do not see anything.',
   '{"type":"pvp","minRank":"D","minLevel":40}'::jsonb),

  ('solen',  'Solen Sunoracle',      'Sunoracle',    'support',
   '{"hp":520,"atk":68,"def":50,"spd":62,"focus":94,"element":"ember"}'::jsonb,
   '/art/chars/solen.webp',
   'A reader of dawns. Where she points, the path opens — and the foe falters.',
   '{"type":"raid","minLevel":55,"raidCodename":"r_dawnsiege"}'::jsonb),

  ('null',   'Null the Voidchild',   'Voidchild',    'hybrid',
   '{"hp":600,"atk":88,"def":62,"spd":78,"focus":88,"element":"void"}'::jsonb,
   '/art/chars/null.webp',
   'A child without a name found at the rim of the Voidmaw. The Aether refuses to map them.',
   '{"type":"secret","minLevel":80,"flag":"discovery_voidmaw_100"}'::jsonb)
ON CONFLICT (codename) DO NOTHING;
