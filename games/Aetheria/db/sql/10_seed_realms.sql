-- AETHERIA · 10 · Seed realms (canonical 6 realms + Aether Rift bonus zone)
\connect aetheria
INSERT INTO realms (name, theme, color_hex, order_index, description) VALUES
  ('Verdant Reach', 'Awakening forests',                 '#3CB371', 1,
   'Living forests stir for the first time in a millennium; bloom storms erupt without warning.'),
  ('Ember Wastes',  'Volcanic ruins',                    '#D9531E', 2,
   'A scorched continent of black-glass cities; lava tides and ashen gales scour the horizon.'),
  ('Frostspire',    'Ice citadels & wraiths',            '#5BC0EB', 3,
   'Crystalline towers where frozen sentinels still patrol; blizzards bury the unwary.'),
  ('Tideglass',     'Sunken cathedrals',                 '#3F51B5', 4,
   'Drowned spires beneath a glassy sea; leviathans circle, drawn by the Shard''s pulse.'),
  ('Skyfall Vault', 'Cloud fortresses, gravity',         '#F4B400', 5,
   'Inverted citadels where gravity shifts every minute and the wind cuts like a blade.'),
  ('Voidmaw',       'The shattered core',                '#7A2BD8', 6,
   'The wound at the world''s center, where reality glitches and the Void hungers.'),
  ('Aether Rift',   'Bonus rifts (post-game)',           '#E5E5FF', 7,
   'Tears in the Aetherweave that bleed through realms; only the worthy may enter.')
ON CONFLICT (name) DO NOTHING;
