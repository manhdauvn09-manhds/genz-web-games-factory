-- AETHERIA · 13 · Seed items + shop + currency definitions
\connect aetheria

INSERT INTO items (codename, name, tier, type, effect, icon_url, max_stack) VALUES
  -- Currencies
  ('cur_gold',   'Gold',          'common',     'currency',
   '{"currency":"gold"}'::jsonb,            '/icons/item/gold.svg',          999999999),
  ('cur_aether', 'Aether',        'rare',       'currency',
   '{"currency":"aether"}'::jsonb,          '/icons/item/aether.svg',         999999),
  ('cur_shard',  'Soul Shard',    'epic',       'currency',
   '{"currency":"shard"}'::jsonb,           '/icons/item/shard.svg',          999999),

  -- Materials
  ('mat_verdant_seed', 'Verdant Seed', 'common', 'material',
   '{"craft":"verdant"}'::jsonb,            '/icons/item/seed.svg',           9999),
  ('mat_ember_core',   'Ember Core',   'rare',   'material',
   '{"craft":"ember"}'::jsonb,              '/icons/item/ember_core.svg',     9999),
  ('mat_void_sliver',  'Void Sliver',  'epic',   'material',
   '{"craft":"void"}'::jsonb,               '/icons/item/void_sliver.svg',    9999),

  -- Consumables
  ('con_minor_potion', 'Minor Potion', 'common', 'consumable',
   '{"on_use":{"heal":{"base":120}}}'::jsonb, '/icons/item/potion_minor.svg', 99),
  ('con_aether_elixir','Aether Elixir','rare',   'consumable',
   '{"on_use":{"buff":{"focus":20,"turns":2},"ap":1}}'::jsonb,'/icons/item/elixir.svg',99),
  ('con_revive_charm', 'Revive Charm', 'epic',   'consumable',
   '{"on_use":{"revive":true,"hp":"50%"}}'::jsonb,'/icons/item/charm_revive.svg',5),

  -- Weapons
  ('wpn_starter_blade',  'Wanderer''s Blade', 'common', 'weapon',
   '{"slot":"main","atk":12,"element":"any"}'::jsonb,'/icons/item/wpn_blade.svg', 1),
  ('wpn_emberfang',      'Emberfang',          'rare',   'weapon',
   '{"slot":"main","atk":28,"element":"ember","onHit":{"burnChance":15}}'::jsonb,'/icons/item/wpn_emberfang.svg',1),
  ('wpn_frostsong',      'Frostsong',          'epic',   'weapon',
   '{"slot":"main","atk":42,"element":"frost","onHit":{"freezeChance":20}}'::jsonb,'/icons/item/wpn_frostsong.svg',1),
  ('wpn_aether_lance',   'Aether Lance',       'mythic', 'weapon',
   '{"slot":"main","atk":68,"element":"aether","passive":{"critDmg":30}}'::jsonb,'/icons/item/wpn_aether_lance.svg',1),
  ('wpn_void_reaver',    'Voidreaver',         'aetherforged', 'weapon',
   '{"slot":"main","atk":92,"element":"void","ultimate":"reality_cleave"}'::jsonb,'/icons/item/wpn_voidreaver.svg',1),

  -- Armor
  ('arm_woven_robe',  'Woven Robe',     'common', 'armor',
   '{"slot":"body","def":10}'::jsonb,            '/icons/item/arm_robe.svg',  1),
  ('arm_oakmail',     'Oakmail',        'rare',   'armor',
   '{"slot":"body","def":24,"resist":{"verdant":15}}'::jsonb,'/icons/item/arm_oakmail.svg',1),
  ('arm_glacier_plate','Glacier Plate', 'epic',   'armor',
   '{"slot":"body","def":42,"resist":{"frost":25}}'::jsonb, '/icons/item/arm_glacier.svg',1),
  ('arm_skyweave',    'Skyweave',       'mythic', 'armor',
   '{"slot":"body","def":58,"buff":{"spd":10},"resist":{"sky":30}}'::jsonb,'/icons/item/arm_skyweave.svg',1),

  -- Relics
  ('rel_focus_lens',  'Focus Lens',     'rare',   'relic',
   '{"slot":"trinket","focus":10}'::jsonb,        '/icons/item/rel_lens.svg', 1),
  ('rel_warmark',     'Warmark Sigil',  'epic',   'relic',
   '{"slot":"trinket","atk":15,"def":10}'::jsonb, '/icons/item/rel_warmark.svg',1),
  ('rel_aether_core', 'Aether Core',    'mythic', 'relic',
   '{"slot":"trinket","apMax":4,"focus":20}'::jsonb,'/icons/item/rel_aether_core.svg',1),

  -- Skins (cosmetic, no power)
  ('skin_aevra_starlit','Aevra · Starlit',  'epic', 'skin',
   '{"target":"aevra","palette":"starlit"}'::jsonb,'/icons/skin/aevra_starlit.webp',1),
  ('skin_kyo_obsidian', 'Kyo · Obsidian',   'epic', 'skin',
   '{"target":"kyo","palette":"obsidian"}'::jsonb,'/icons/skin/kyo_obsidian.webp',1)
ON CONFLICT (codename) DO NOTHING;

-- Shop items (gold + aether priced; mythic are aether-locked)
INSERT INTO shop_items (item_id, currency_type, price, stock) VALUES
  ((SELECT id FROM items WHERE codename='con_minor_potion'),  'gold',   200,  NULL),
  ((SELECT id FROM items WHERE codename='con_aether_elixir'), 'gold',   1500, NULL),
  ((SELECT id FROM items WHERE codename='con_revive_charm'),  'gold',   8000, NULL),
  ((SELECT id FROM items WHERE codename='wpn_emberfang'),     'gold',   12000, NULL),
  ((SELECT id FROM items WHERE codename='arm_oakmail'),       'gold',   9000,  NULL),
  ((SELECT id FROM items WHERE codename='wpn_aether_lance'),  'aether', 800,   50),
  ((SELECT id FROM items WHERE codename='arm_skyweave'),      'aether', 600,   100),
  ((SELECT id FROM items WHERE codename='rel_aether_core'),   'aether', 1200,  20),
  ((SELECT id FROM items WHERE codename='skin_aevra_starlit'),'aether', 400,   NULL),
  ((SELECT id FROM items WHERE codename='skin_kyo_obsidian'), 'aether', 400,   NULL);
