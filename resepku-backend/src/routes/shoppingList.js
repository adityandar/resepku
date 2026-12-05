const express = require('express');
const { v4: uuidv4 } = require('uuid');
const db = require('../db');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

// GET /api/shopping-list
router.get('/', requireAuth, (req, res) => {
  const rows = db.prepare(`
    SELECT id, name, amount_label, source_recipe_title, is_checked, created_at
    FROM shopping_items
    WHERE user_id = ?
    ORDER BY is_checked ASC, created_at DESC
  `).all(req.user.id);

  const data = rows.map((r) => ({ ...r, is_checked: Boolean(r.is_checked) }));
  res.json({ data });
});

// POST /api/shopping-list (Mendukung single item atau array { items: [...] })
router.post('/', requireAuth, (req, res) => {
  const incomingItems = Array.isArray(req.body.items) ? req.body.items : [req.body];
  const validItems = incomingItems.filter((item) => item && item.name);

  if (validItems.length === 0) {
    return res.status(400).json({ error: 'Minimal 1 item dengan field name wajib dikirim' });
  }

  const now = new Date().toISOString();
  const insertStmt = db.prepare(`
    INSERT INTO shopping_items (id, user_id, name, amount_label, source_recipe_title, is_checked, created_at)
    VALUES (?, ?, ?, ?, ?, 0, ?)
  `);

  const created = [];
  const insertTx = db.transaction(() => {
    for (const item of validItems) {
      const id = uuidv4();
      const name = String(item.name).trim();
      const amountLabel = String(item.amount_label || '').trim();
      const sourceTitle = item.source_recipe_title ? String(item.source_recipe_title).trim() : null;
      insertStmt.run(id, req.user.id, name, amountLabel, sourceTitle, now);
      created.push({
        id,
        name,
        amount_label: amountLabel,
        source_recipe_title: sourceTitle,
        is_checked: false,
        created_at: now
      });
    }
  });

  insertTx();
  res.status(201).json({ data: created });
});

// PATCH /api/shopping-list/:id/toggle
router.patch('/:id/toggle', requireAuth, (req, res) => {
  const item = db.prepare('SELECT * FROM shopping_items WHERE id = ? AND user_id = ?').get(req.params.id, req.user.id);
  if (!item) {
    return res.status(404).json({ error: 'Item belanja tidak ditemukan' });
  }

  const nextStatus = item.is_checked ? 0 : 1;
  db.prepare('UPDATE shopping_items SET is_checked = ? WHERE id = ?').run(nextStatus, item.id);
  res.json({ id: item.id, is_checked: Boolean(nextStatus) });
});

// DELETE /api/shopping-list/checked (Hapus semua yang sudah dicentang)
router.delete('/checked', requireAuth, (req, res) => {
  const info = db.prepare('DELETE FROM shopping_items WHERE user_id = ? AND is_checked = 1').run(req.user.id);
  res.json({ deleted_count: info.changes });
});

// DELETE /api/shopping-list/:id
router.delete('/:id', requireAuth, (req, res) => {
  const info = db.prepare('DELETE FROM shopping_items WHERE id = ? AND user_id = ?').run(req.params.id, req.user.id);
  if (info.changes === 0) {
    return res.status(404).json({ error: 'Item belanja tidak ditemukan' });
  }
  res.json({ message: 'Item dihapus' });
});

module.exports = router;
