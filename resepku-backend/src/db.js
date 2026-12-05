const fs = require('fs');
const path = require('path');
const { DatabaseSync } = require('node:sqlite');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');

const dataDir = path.join(__dirname, '..', 'data');
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

const db = new DatabaseSync(path.join(dataDir, 'resepku.db'));
db.exec('PRAGMA journal_mode = WAL;');
db.exec('PRAGMA foreign_keys = ON;');

db.transaction = (fn) => (...args) => {
  db.exec('BEGIN IMMEDIATE');
  try {
    const result = fn(...args);
    db.exec('COMMIT');
    return result;
  } catch (err) {
    db.exec('ROLLBACK');
    throw err;
  }
};``

// 1. Inisialisasi Skema Tabel
db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS recipes (
    id TEXT PRIMARY KEY,
    user_id TEXT,
    title TEXT NOT NULL,
    description TEXT DEFAULT '',
    category TEXT NOT NULL,
    prep_time_minutes INTEGER DEFAULT 0,
    cook_time_minutes INTEGER NOT NULL,
    default_servings INTEGER DEFAULT 2,
    image_url TEXT,
    is_pre_seeded INTEGER DEFAULT 0,
    created_at TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
  );

  CREATE TABLE IF NOT EXISTS ingredients (
    id TEXT PRIMARY KEY,
    recipe_id TEXT NOT NULL,
    name TEXT NOT NULL,
    quantity REAL,
    unit TEXT NOT NULL,
    sort_order INTEGER DEFAULT 0,
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS cooking_steps (
    id TEXT PRIMARY KEY,
    recipe_id TEXT NOT NULL,
    step_number INTEGER NOT NULL,
    instruction TEXT NOT NULL,
    timer_seconds INTEGER,
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS favorites (
    user_id TEXT NOT NULL,
    recipe_id TEXT NOT NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (user_id, recipe_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS shopping_items (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    name TEXT NOT NULL,
    amount_label TEXT NOT NULL,
    source_recipe_title TEXT,
    is_checked INTEGER DEFAULT 0,
    created_at TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
  );
`);

// 2. Auto-Seed Data Awal
function seedDatabase() {
  const count = db.prepare('SELECT COUNT(*) as total FROM recipes').get().total;
  if (count > 0) return;

  const now = new Date().toISOString();
  const demoUserId = uuidv4();
  const passwordHash = bcrypt.hashSync('password123', 10);

  db.prepare(`
    INSERT INTO users (id, name, email, password_hash, created_at)
    VALUES (?, ?, ?, ?, ?)
  `).run(demoUserId, 'Chef Demo', 'demo@resepku.app', passwordHash, now);

  const seedRecipes = [
    {
      title: 'Nasi Goreng Kampung Spesial',
      description: 'Nasi goreng gurih aroma terasi bakar dan bawang putih geprek, cocok untuk sarapan maupun makan malam kilat.',
      category: 'Sarapan',
      prep_time_minutes: 10,
      cook_time_minutes: 12,
      default_servings: 2,
      image_url: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=800',
      ingredients: [
        { name: 'Nasi putih dingin', quantity: 400, unit: 'gr' },
        { name: 'Telur ayam', quantity: 2, unit: 'butir' },
        { name: 'Bawang putih', quantity: 3, unit: 'siung' },
        { name: 'Bawang merah', quantity: 4, unit: 'siung' },
        { name: 'Kecap manis', quantity: 2, unit: 'sdm' },
        { name: 'Terasi bakar', quantity: 0.5, unit: 'sdt' },
        { name: 'Garam & merica', quantity: null, unit: 'secukupnya' }
      ],
      steps: [
        { instruction: 'Haluskan bawang merah, bawang putih, dan terasi bakar hingga harum.', timer_seconds: null },
        { instruction: 'Panaskan 2 sdm minyak, buat telur orak-arik lalu sisihkan di pinggir wajan.', timer_seconds: 90 },
        { instruction: 'Tumis bumbu halus hingga matang dan harum selama 2 menit.', timer_seconds: 120 },
        { instruction: 'Masukkan nasi putih, kecap manis, garam, dan merica. Aduk dengan api besar hingga berasap.', timer_seconds: 300 }
      ]
    },
    {
      title: 'Ayam Kecap Mentega',
      description: 'Potongan ayam goreng juicy berbalut saus mentega manis gurih dengan aroma bawang bombay.',
      category: 'Makan Siang',
      prep_time_minutes: 15,
      cook_time_minutes: 25,
      default_servings: 3,
      image_url: 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=800',
      ingredients: [
        { name: 'Daging ayam potong', quantity: 500, unit: 'gr' },
        { name: 'Mentega / margarin', quantity: 2, unit: 'sdm' },
        { name: 'Bawang bombay iris', quantity: 1, unit: 'buah' },
        { name: 'Bawang putih cincang', quantity: 3, unit: 'siung' },
        { name: 'Kecap manis', quantity: 3, unit: 'sdm' },
        { name: 'Saus tiram', quantity: 1, unit: 'sdm' },
        { name: 'Air matang', quantity: 100, unit: 'ml' }
      ],
      steps: [
        { instruction: 'Lumuri ayam dengan garam dan jeruk nipis, lalu goreng hingga kuning keemasan.', timer_seconds: 600 },
        { instruction: 'Lelehkan mentega di wajan baru, tumis bawang putih dan bawang bombay hingga layu.', timer_seconds: 120 },
        { instruction: 'Masukkan ayam goreng, kecap manis, saus tiram, dan air. Masak hingga kuah mengental.', timer_seconds: 480 }
      ]
    },
    {
      title: 'Sop Bening Bayam Jagung',
      description: 'Sayur kuah segar rendah minyak dengan manis alami dari jagung pipil dan kunci temu.',
      category: 'Makan Malam',
      prep_time_minutes: 10,
      cook_time_minutes: 15,
      default_servings: 2,
      image_url: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800',
      ingredients: [
        { name: 'Bayam segar petik', quantity: 150, unit: 'gr' },
        { name: 'Jagung manis potong', quantity: 1, unit: 'buah' },
        { name: 'Bawang merah iris', quantity: 3, unit: 'siung' },
        { name: 'Temu kunci geprek', quantity: 2, unit: 'cm' },
        { name: 'Air', quantity: 750, unit: 'ml' },
        { name: 'Garam & gula pasir', quantity: null, unit: 'secukupnya' }
      ],
      steps: [
        { instruction: 'Didihkan air bersama irisan bawang merah dan temu kunci selama 5 menit.', timer_seconds: 300 },
        { instruction: 'Masukkan potongan jagung manis, masak hingga empuk.', timer_seconds: 360 },
        { instruction: 'Masukkan daun bayam, garam, dan sedikit gula. Masak sebentar agar bayam tetap hijau.', timer_seconds: 120 }
      ]
    },
    {
      title: 'Pisang Goreng Crispy Wijen',
      description: 'Camilan sore renyah di luar dan lembut manis di dalam dengan taburan wijen sangrai.',
      category: 'Camilan',
      prep_time_minutes: 10,
      cook_time_minutes: 15,
      default_servings: 4,
      image_url: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=800',
      ingredients: [
        { name: 'Pisang kepok matang', quantity: 6, unit: 'buah' },
        { name: 'Tepung terigu', quantity: 100, unit: 'gr' },
        { name: 'Tepung beras', quantity: 30, unit: 'gr' },
        { name: 'Biji wijen putih', quantity: 1, unit: 'sdm' },
        { name: 'Air es', quantity: 150, unit: 'ml' },
        { name: 'Sejumput garam', quantity: null, unit: 'secukupnya' }
      ],
      steps: [
        { instruction: 'Campur tepung terigu, tepung beras, wijen, garam, dan air es hingga adonan kental rata.', timer_seconds: null },
        { instruction: 'Belah pisang membentuk kipas, celupkan ke dalam adonan tepung.', timer_seconds: null },
        { instruction: 'Goreng dalam minyak panas api sedang hingga renyah keemasan.', timer_seconds: 420 }
      ]
    },
    {
      title: 'Es Kopi Susu Gula Aren',
      description: 'Kopi susu kekinian ala kafe dengan perpaduan espresso pekat dan sirup gula aren wangi.',
      category: 'Minuman',
      prep_time_minutes: 5,
      cook_time_minutes: 5,
      default_servings: 1,
      image_url: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=800',
      ingredients: [
        { name: 'Espresso / kopi hitam pekat', quantity: 60, unit: 'ml' },
        { name: 'Susu cair full cream', quantity: 150, unit: 'ml' },
        { name: 'Gula aren cair', quantity: 25, unit: 'ml' },
        { name: 'Es batu', quantity: 1, unit: 'gelas' }
      ],
      steps: [
        { instruction: 'Tuang gula aren cair ke dasar gelas saji.', timer_seconds: null },
        { instruction: 'Masukkan es batu hingga penuh, lalu tuang susu cair perlahan.', timer_seconds: null },
        { instruction: 'Tuang espresso di bagian paling atas untuk efek layer.', timer_seconds: null }
      ]
    }
  ];

  const insertRecipe = db.prepare(`
    INSERT INTO recipes (id, user_id, title, description, category, prep_time_minutes, cook_time_minutes, default_servings, image_url, is_pre_seeded, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?)
  `);
  const insertIngredient = db.prepare(`
    INSERT INTO ingredients (id, recipe_id, name, quantity, unit, sort_order)
    VALUES (?, ?, ?, ?, ?, ?)
  `);
  const insertStep = db.prepare(`
    INSERT INTO cooking_steps (id, recipe_id, step_number, instruction, timer_seconds)
    VALUES (?, ?, ?, ?, ?)
  `);

  const runSeed = db.transaction(() => {
    for (const r of seedRecipes) {
      const recipeId = uuidv4();
      insertRecipe.run(
        recipeId,
        null,
        r.title,
        r.description,
        r.category,
        r.prep_time_minutes,
        r.cook_time_minutes,
        r.default_servings,
        r.image_url,
        now
      );

      r.ingredients.forEach((ing, idx) => {
        insertIngredient.run(uuidv4(), recipeId, ing.name, ing.quantity, ing.unit, idx);
      });

      r.steps.forEach((st, idx) => {
        insertStep.run(uuidv4(), recipeId, idx + 1, st.instruction, st.timer_seconds);
      });
    }
  });

  runSeed();
  console.log('Database seeded: demo@resepku.app (password123) + 5 resep awal.');
}

seedDatabase();

module.exports = db;
