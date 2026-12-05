const express = require('express');
const fs = require('fs');
const path = require('path');
const multer = require('multer');
const { v4: uuidv4 } = require('uuid');
const db = require('../db');
const { optionalAuth, requireAuth } = require('../middleware/auth');

const router = express.Router();

// Konfigurasi Upload Foto Lokal
const uploadDir = path.join(__dirname, '..', '..', 'uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname) || '.jpg';
    cb(null, `${uuidv4()}${ext}`);
  }
});
const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 } // Maksimal 5MB
});

function resolveImageUrl(req, imageUrl) {
  if (!imageUrl) return null;
  if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) return imageUrl;
  return `${req.protocol}://${req.get('host')}${imageUrl}`;
}

function parseJsonArray(raw) {
  if (!raw) return [];
  if (Array.isArray(raw)) return raw;
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function hydrateRecipe(req, recipeRow, userId = null) {
  const ingredients = db.prepare(
    'SELECT id, name, quantity, unit FROM ingredients WHERE recipe_id = ? ORDER BY sort_order ASC'
  ).all(recipeRow.id);

  const steps = db.prepare(
    'SELECT id, step_number, instruction, timer_seconds FROM cooking_steps WHERE recipe_id = ? ORDER BY step_number ASC'
  ).all(recipeRow.id);

  let isFavorite = false;
  if (userId) {
    const fav = db.prepare('SELECT 1 FROM favorites WHERE user_id = ? AND recipe_id = ?').get(userId, recipeRow.id);
    isFavorite = Boolean(fav);
  }

  return {
    id: recipeRow.id,
    user_id: recipeRow.user_id,
    title: recipeRow.title,
    description: recipeRow.description,
    category: recipeRow.category,
    prep_time_minutes: recipeRow.prep_time_minutes,
    cook_time_minutes: recipeRow.cook_time_minutes,
    default_servings: recipeRow.default_servings,
    image_url: resolveImageUrl(req, recipeRow.image_url),
    is_pre_seeded: Boolean(recipeRow.is_pre_seeded),
    is_favorite: isFavorite,
    created_at: recipeRow.created_at,
    ingredients,
    steps
  };
}

// GET /api/recipes?search=&category=&maxCookTime=
router.get('/', optionalAuth, (req, res) => {
  const { search, category, maxCookTime } = req.query;
  const conditions = [];
  const params = [];

  if (category && category !== 'Semua') {
    conditions.push('r.category = ?');
    params.push(category);
  }

  if (maxCookTime && !Number.isNaN(Number(maxCookTime))) {
    conditions.push('r.cook_time_minutes <= ?');
    params.push(Number(maxCookTime));
  }

  if (search && search.trim() !== '') {
    const keyword = `%${search.trim().toLowerCase()}%`;
    conditions.push(`(
      LOWER(r.title) LIKE ?
      OR EXISTS (
        SELECT 1 FROM ingredients i
        WHERE i.recipe_id = r.id AND LOWER(i.name) LIKE ?
      )
    )`);
    params.push(keyword, keyword);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const rows = db.prepare(`SELECT r.* FROM recipes r ${whereClause} ORDER BY r.created_at DESC`).all(...params);

  const userId = req.user ? req.user.id : null;
  const result = rows.map((row) => hydrateRecipe(req, row, userId));
  res.json({ data: result });
});

// GET /api/recipes/favorites/list (Daftar resep favorit user)
router.get('/favorites/list', requireAuth, (req, res) => {
  const rows = db.prepare(`
    SELECT r.* FROM recipes r
    INNER JOIN favorites f ON f.recipe_id = r.id
    WHERE f.user_id = ?
    ORDER BY f.created_at DESC
  `).all(req.user.id);

  const result = rows.map((row) => hydrateRecipe(req, row, req.user.id));
  res.json({ data: result });
});

// GET /api/recipes/:id
router.get('/:id', optionalAuth, (req, res) => {
  const row = db.prepare('SELECT * FROM recipes WHERE id = ?').get(req.params.id);
  if (!row) {
    return res.status(404).json({ error: 'Resep tidak ditemukan' });
  }
  const userId = req.user ? req.user.id : null;
  res.json({ data: hydrateRecipe(req, row, userId) });
});

// POST /api/recipes (Create Resep + Optional Image Upload)
router.post('/', requireAuth, upload.single('image'), (req, res) => {
  const { title, description = '', category, prep_time_minutes = 0, cook_time_minutes, default_servings = 2 } = req.body;
  const ingredients = parseJsonArray(req.body.ingredients);
  const steps = parseJsonArray(req.body.steps);

  if (!title || !category || !cook_time_minutes || ingredients.length === 0 || steps.length === 0) {
    return res.status(400).json({
      error: 'Field title, category, cook_time_minutes, ingredients (min 1), dan steps (min 1) wajib diisi'
    });
  }

  const recipeId = uuidv4();
  const now = new Date().toISOString();
  const imageUrl = req.file ? `/uploads/${req.file.filename}` : (req.body.image_url || null);

  const insertRecipe = db.prepare(`
    INSERT INTO recipes (id, user_id, title, description, category, prep_time_minutes, cook_time_minutes, default_servings, image_url, is_pre_seeded, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)
  `);
  const insertIng = db.prepare(`
    INSERT INTO ingredients (id, recipe_id, name, quantity, unit, sort_order)
    VALUES (?, ?, ?, ?, ?, ?)
  `);
  const insertStep = db.prepare(`
    INSERT INTO cooking_steps (id, recipe_id, step_number, instruction, timer_seconds)
    VALUES (?, ?, ?, ?, ?)
  `);

  const createTx = db.transaction(() => {
    insertRecipe.run(
      recipeId,
      req.user.id,
      title.trim(),
      description.trim(),
      category.trim(),
      Number(prep_time_minutes) || 0,
      Number(cook_time_minutes),
      Number(default_servings) || 2,
      imageUrl,
      now
    );

    ingredients.forEach((ing, idx) => {
      const qty = ing.quantity === null || ing.quantity === undefined || ing.quantity === ''
        ? null
        : Number(ing.quantity);
      insertIng.run(uuidv4(), recipeId, String(ing.name).trim(), qty, String(ing.unit || '').trim(), idx);
    });

    steps.forEach((st, idx) => {
      const instruction = typeof st === 'string' ? st : st.instruction;
      const timer = typeof st === 'object' && st.timer_seconds ? Number(st.timer_seconds) : null;
      insertStep.run(uuidv4(), recipeId, idx + 1, String(instruction).trim(), timer);
    });
  });

  createTx();
  const created = db.prepare('SELECT * FROM recipes WHERE id = ?').get(recipeId);
  res.status(201).json({ data: hydrateRecipe(req, created, req.user.id) });
});

// PUT /api/recipes/:id (Update Resep)
router.put('/:id', requireAuth, upload.single('image'), (req, res) => {
  const existing = db.prepare('SELECT * FROM recipes WHERE id = ?').get(req.params.id);
  if (!existing) {
    return res.status(404).json({ error: 'Resep tidak ditemukan' });
  }
  if (existing.is_pre_seeded || existing.user_id !== req.user.id) {
    return res.status(403).json({ error: 'Kamu hanya bisa mengedit resep buatan sendiri' });
  }

  const title = req.body.title !== undefined ? req.body.title.trim() : existing.title;
  const description = req.body.description !== undefined ? req.body.description.trim() : existing.description;
  const category = req.body.category !== undefined ? req.body.category.trim() : existing.category;
  const prepTime = req.body.prep_time_minutes !== undefined ? Number(req.body.prep_time_minutes) : existing.prep_time_minutes;
  const cookTime = req.body.cook_time_minutes !== undefined ? Number(req.body.cook_time_minutes) : existing.cook_time_minutes;
  const servings = req.body.default_servings !== undefined ? Number(req.body.default_servings) : existing.default_servings;
  const imageUrl = req.file ? `/uploads/${req.file.filename}` : (req.body.image_url !== undefined ? req.body.image_url : existing.image_url);

  const hasIngredients = req.body.ingredients !== undefined;
  const hasSteps = req.body.steps !== undefined;
  const ingredients = hasIngredients ? parseJsonArray(req.body.ingredients) : null;
  const steps = hasSteps ? parseJsonArray(req.body.steps) : null;

  const updateTx = db.transaction(() => {
    db.prepare(`
      UPDATE recipes
      SET title = ?, description = ?, category = ?, prep_time_minutes = ?, cook_time_minutes = ?, default_servings = ?, image_url = ?
      WHERE id = ?
    `).run(title, description, category, prepTime, cookTime, servings, imageUrl, existing.id);

    if (hasIngredients) {
      db.prepare('DELETE FROM ingredients WHERE recipe_id = ?').run(existing.id);
      const insertIng = db.prepare('INSERT INTO ingredients (id, recipe_id, name, quantity, unit, sort_order) VALUES (?, ?, ?, ?, ?, ?)');
      ingredients.forEach((ing, idx) => {
        const qty = ing.quantity === null || ing.quantity === undefined || ing.quantity === '' ? null : Number(ing.quantity);
        insertIng.run(uuidv4(), existing.id, String(ing.name).trim(), qty, String(ing.unit || '').trim(), idx);
      });
    }

    if (hasSteps) {
      db.prepare('DELETE FROM cooking_steps WHERE recipe_id = ?').run(existing.id);
      const insertStep = db.prepare('INSERT INTO cooking_steps (id, recipe_id, step_number, instruction, timer_seconds) VALUES (?, ?, ?, ?, ?)');
      steps.forEach((st, idx) => {
        const instruction = typeof st === 'string' ? st : st.instruction;
        const timer = typeof st === 'object' && st.timer_seconds ? Number(st.timer_seconds) : null;
        insertStep.run(uuidv4(), existing.id, idx + 1, String(instruction).trim(), timer);
      });
    }
  });

  updateTx();
  const updated = db.prepare('SELECT * FROM recipes WHERE id = ?').get(existing.id);
  res.json({ data: hydrateRecipe(req, updated, req.user.id) });
});

// DELETE /api/recipes/:id
router.delete('/:id', requireAuth, (req, res) => {
  const existing = db.prepare('SELECT * FROM recipes WHERE id = ?').get(req.params.id);
  if (!existing) {
    return res.status(404).json({ error: 'Resep tidak ditemukan' });
  }
  if (existing.is_pre_seeded || existing.user_id !== req.user.id) {
    return res.status(403).json({ error: 'Kamu hanya bisa menghapus resep buatan sendiri' });
  }

  db.prepare('DELETE FROM recipes WHERE id = ?').run(existing.id);
  res.json({ message: 'Resep berhasil dihapus' });
});

// POST /api/recipes/:id/favorite (Toggle Favorit)
router.post('/:id/favorite', requireAuth, (req, res) => {
  const recipe = db.prepare('SELECT id FROM recipes WHERE id = ?').get(req.params.id);
  if (!recipe) {
    return res.status(404).json({ error: 'Resep tidak ditemukan' });
  }

  const existing = db.prepare('SELECT 1 FROM favorites WHERE user_id = ? AND recipe_id = ?').get(req.user.id, recipe.id);
  if (existing) {
    db.prepare('DELETE FROM favorites WHERE user_id = ? AND recipe_id = ?').run(req.user.id, recipe.id);
    return res.json({ is_favorite: false });
  } else {
    db.prepare('INSERT INTO favorites (user_id, recipe_id, created_at) VALUES (?, ?, ?)')
      .run(req.user.id, recipe.id, new Date().toISOString());
    return res.json({ is_favorite: true });
  }
});

module.exports = router;
