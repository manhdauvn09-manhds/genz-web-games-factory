/**
 * AETHERIA · Prisma-based seeder (alternative to raw SQL in db/sql/1*).
 * Used when the team prefers `prisma db seed` over `psql` on local dev machines.
 *
 * Usage: package.json
 *   "prisma": { "seed": "tsx db/seed/seed.ts" }
 *   "scripts": { "db:seed": "prisma db seed" }
 */
import { PrismaClient, Prisma } from '@prisma/client';

const prisma = new PrismaClient();

async function seedRealms() {
  const realms: Prisma.RealmCreateInput[] = [
    { name: 'Verdant Reach', theme: 'Awakening forests',           colorHex: '#3CB371', orderIndex: 1, description: 'Living forests stir for the first time in a millennium.' },
    { name: 'Ember Wastes',  theme: 'Volcanic ruins',              colorHex: '#D9531E', orderIndex: 2, description: 'A scorched continent of black-glass cities.' },
    { name: 'Frostspire',    theme: 'Ice citadels & wraiths',      colorHex: '#5BC0EB', orderIndex: 3, description: 'Crystalline towers where frozen sentinels still patrol.' },
    { name: 'Tideglass',     theme: 'Sunken cathedrals',           colorHex: '#3F51B5', orderIndex: 4, description: 'Drowned spires beneath a glassy sea.' },
    { name: 'Skyfall Vault', theme: 'Cloud fortresses, gravity',   colorHex: '#F4B400', orderIndex: 5, description: 'Inverted citadels where gravity shifts every minute.' },
    { name: 'Voidmaw',       theme: 'The shattered core',          colorHex: '#7A2BD8', orderIndex: 6, description: 'The wound at the world\'s center.' },
    { name: 'Aether Rift',   theme: 'Bonus rifts (post-game)',     colorHex: '#E5E5FF', orderIndex: 7, description: 'Tears in the Aetherweave that bleed through realms.' },
  ];
  for (const r of realms) {
    await prisma.realm.upsert({ where: { name: r.name }, update: {}, create: r });
  }
}

async function seedCharacters() {
  const roster = [
    { codename: 'aevra', name: 'Aevra the Shardborn',  klass: 'Aetherwalker', role: 'hybrid',  baseStats: { hp:520, atk:78, def:42, spd:92, focus:80, element:'aether' }, unlock: { type:'default' } },
    { codename: 'kyo',   name: 'Kyo of the Stillblade', klass: 'Bladepriest', role: 'tank',    baseStats: { hp:760, atk:62, def:78, spd:58, focus:60, element:'frost'  }, unlock: { type:'quest', level:11, questCodename:'q_kyo_unlock' } },
    { codename: 'lyra',  name: 'Lyra Tempestcaller',    klass: 'Stormcaller', role: 'dps',     baseStats: { hp:480, atk:96, def:34, spd:72, focus:92, element:'sky'    }, unlock: { type:'quest', level:18, questCodename:'q_lyra_unlock' } },
    { codename: 'brann', name: 'Brann Earthwarden',     klass: 'Earthwarden', role: 'tank',    baseStats: { hp:880, atk:58, def:92, spd:42, focus:50, element:'verdant'}, unlock: { type:'quest', level:25, questCodename:'q_brann_unlock' } },
    { codename: 'mira',  name: 'Mira Lifebinder',       klass: 'Lifebinder',  role: 'support', baseStats: { hp:540, atk:52, def:48, spd:68, focus:98, element:'verdant'}, unlock: { type:'quest', level:32, questCodename:'q_mira_unlock' } },
    { codename: 'vex',   name: 'Vex Shadowblade',       klass: 'Shadowblade', role: 'dps',     baseStats: { hp:460, atk:108,def:36, spd:102,focus:70, element:'void'   }, unlock: { type:'pvp', minRank:'D', minLevel:40 } },
    { codename: 'solen', name: 'Solen Sunoracle',       klass: 'Sunoracle',   role: 'support', baseStats: { hp:520, atk:68, def:50, spd:62, focus:94, element:'ember'  }, unlock: { type:'raid', minLevel:55, raidCodename:'r_dawnsiege' } },
    { codename: 'null',  name: 'Null the Voidchild',    klass: 'Voidchild',   role: 'hybrid',  baseStats: { hp:600, atk:88, def:62, spd:78, focus:88, element:'void'   }, unlock: { type:'secret', minLevel:80, flag:'discovery_voidmaw_100' } },
  ];
  for (const c of roster) {
    await prisma.character.upsert({
      where: { codename: c.codename },
      update: {},
      create: {
        codename: c.codename,
        name: c.name,
        class: c.klass,
        role: c.role,
        baseStats: c.baseStats,
        unlockRequirement: c.unlock,
        artUrl: `/art/chars/${c.codename}.webp`,
      },
    });
  }
}

async function main() {
  console.log('seeding realms…');     await seedRealms();
  console.log('seeding characters…'); await seedCharacters();
  // Skills, items, levels, quests are large — keep them in raw SQL (db/sql/12-16).
  // The TS seeder is intentionally kept small to remain readable / mergeable.
  console.log('done. For full data run: bash db/run_all.sh');
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(async () => { await prisma.$disconnect(); });
