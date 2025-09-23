/* Minimal Express + MySQL backend for ManaFlow */
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { getPool } = require('./db');

const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));

// Health
app.get('/api/health', (req, res) => {
  res.json({ ok: true, time: new Date().toISOString() });
});

// Create table if not exists helper
async function ensureSchema() {
  const pool = getPool();
  await pool.query(`
    CREATE TABLE IF NOT EXISTS meals (
      id BIGINT PRIMARY KEY AUTO_INCREMENT,
      date DATE NOT NULL,
      type VARCHAR(20) NOT NULL,
      title VARCHAR(255) NOT NULL,
      is_detox TINYINT(1) NOT NULL DEFAULT 0,
      steps TEXT,
      ingredients_json JSON,
      created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
      UNIQUE KEY uniq_date_type (date, type),
      INDEX idx_date (date),
      INDEX idx_type (type)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
  `);
}

// Bulk import endpoint: POST /api/meals/import
app.post('/api/meals/import', async (req, res) => {
  const items = Array.isArray(req.body.items) ? req.body.items : [];
  if (!items.length) return res.status(400).json({ error: 'items required' });

  try {
    await ensureSchema();
    const pool = getPool();

    const insertSql = `
      INSERT INTO meals (date, type, title, is_detox, steps, ingredients_json)
      VALUES (?, ?, ?, ?, ?, CAST(? AS JSON))
      ON DUPLICATE KEY UPDATE
        title = VALUES(title),
        is_detox = VALUES(is_detox),
        steps = VALUES(steps),
        ingredients_json = VALUES(ingredients_json)
    `;

    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();
      for (const it of items) {
        const ingredientsJson = JSON.stringify(it.ingredients || []);
        await conn.query(insertSql, [
          it.date,
          String(it.type || '').toLowerCase(),
          it.title || 'Meal',
          it.is_detox ? 1 : 0,
          it.steps || '',
          ingredientsJson,
        ]);
      }
      await conn.commit();
    } catch (e) {
      await conn.rollback();
      throw e;
    } finally {
      conn.release();
    }

    res.json({ ok: true, count: items.length });
  } catch (e) {
    console.error('Bulk import failed', e);
    res.status(500).json({ error: 'bulk_import_failed' });
  }
});

// Single import endpoint: POST /api/meals/import-one
app.post('/api/meals/import-one', async (req, res) => {
  const it = req.body || {};
  if (!it.date || !it.type) {
    return res.status(400).json({ error: 'date and type are required' });
  }
  try {
    await ensureSchema();
    const pool = getPool();
    const ingredientsJson = JSON.stringify(it.ingredients || []);
    await pool.query(
      `INSERT INTO meals (date, type, title, is_detox, steps, ingredients_json)
       VALUES (?, ?, ?, ?, ?, CAST(? AS JSON))
       ON DUPLICATE KEY UPDATE
         title = VALUES(title),
         is_detox = VALUES(is_detox),
         steps = VALUES(steps),
         ingredients_json = VALUES(ingredients_json)`,
      [
        it.date,
        String(it.type || '').toLowerCase(),
        it.title || 'Meal',
        it.is_detox ? 1 : 0,
        it.steps || '',
        ingredientsJson,
      ]
    );
    res.json({ ok: true });
  } catch (e) {
    console.error('Single import failed', e);
    res.status(500).json({ error: 'single_import_failed' });
  }
});

const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`ManaFlow backend listening on port ${PORT}`);
});
