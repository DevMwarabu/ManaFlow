// migrate_sqlite_to_mysql.js
// Usage example:
// SQLITE_FILE=/absolute/path/to/database.sqlite \
// MYSQL_HOST=127.0.0.1 MYSQL_PORT=3307 MYSQL_USER=root MYSQL_PASSWORD=secret MYSQL_DATABASE=manaflow \
// node tools/migrate_sqlite_to_mysql.js

const sqlite3 = require('sqlite3').verbose();
const mysql = require('mysql2/promise');

async function run() {
  const SQLITE_FILE = process.env.SQLITE_FILE;
  if (!SQLITE_FILE) {
    console.error('Set SQLITE_FILE=/absolute/path/to/database.sqlite');
    process.exit(1);
  }

  const {
    MYSQL_HOST = '127.0.0.1',
    MYSQL_PORT = '3307',
    MYSQL_USER = 'root',
    MYSQL_PASSWORD = 'password',
    MYSQL_DATABASE = 'manaflow',
    MYSQL_SOCKET = '',
  } = process.env;

  console.log(`[migrate] Reading from SQLite: ${SQLITE_FILE}`);
  if (MYSQL_SOCKET) {
    console.log(`[migrate] Writing to MySQL via socket: ${MYSQL_USER}@${MYSQL_SOCKET} db=${MYSQL_DATABASE}`);
  } else {
    console.log(`[migrate] Writing to MySQL: ${MYSQL_USER}@${MYSQL_HOST}:${MYSQL_PORT}/${MYSQL_DATABASE}`);
  }

  const db = new sqlite3.Database(SQLITE_FILE);
  const pool = await mysql.createPool(
    MYSQL_SOCKET
      ? {
          socketPath: MYSQL_SOCKET,
          user: MYSQL_USER,
          password: MYSQL_PASSWORD,
          database: MYSQL_DATABASE,
          waitForConnections: true,
          connectionLimit: 10,
        }
      : {
          host: MYSQL_HOST,
          port: Number(MYSQL_PORT),
          user: MYSQL_USER,
          password: MYSQL_PASSWORD,
          database: MYSQL_DATABASE,
          waitForConnections: true,
          connectionLimit: 10,
        }
  );

  // Create target tables mirroring SQLite schema
  const ensureMealDays = `
    CREATE TABLE IF NOT EXISTS meal_days (
      id BIGINT PRIMARY KEY AUTO_INCREMENT,
      day_number INT NOT NULL,
      label VARCHAR(255) NULL,
      created_at DATETIME NULL,
      updated_at DATETIME NULL,
      UNIQUE KEY meal_days_day_number_unique (day_number)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
  `;
  const ensureMeals = `
    CREATE TABLE IF NOT EXISTS meals (
      id BIGINT PRIMARY KEY AUTO_INCREMENT,
      meal_day_id BIGINT NOT NULL,
      type VARCHAR(20) NOT NULL,
      title VARCHAR(255) NOT NULL,
      ingredients TEXT NULL,
      steps TEXT NULL,
      is_detox TINYINT(1) NOT NULL DEFAULT 0,
      created_at DATETIME NULL,
      updated_at DATETIME NULL,
      INDEX meals_meal_day_id_index (meal_day_id),
      CONSTRAINT fk_meals_meal_day_id FOREIGN KEY (meal_day_id) REFERENCES meal_days(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
  `;
  await pool.query(ensureMealDays);
  await pool.query(ensureMeals);

  // Read from SQLite: meal_days
  const mealDays = await new Promise((resolve, reject) => {
    const all = [];
    db.each(
      `SELECT id, day_number, label, created_at, updated_at FROM meal_days`,
      (err, row) => (err ? reject(err) : all.push(row)),
      (err) => (err ? reject(err) : resolve(all))
    );
  });
  console.log(`[migrate] Found ${mealDays.length} meal_days rows in SQLite.`);

  // Upsert meal_days by id (keep same IDs for FK integrity)
  const insertMealDay = `
    INSERT INTO meal_days (id, day_number, label, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      day_number = VALUES(day_number),
      label = VALUES(label),
      created_at = VALUES(created_at),
      updated_at = VALUES(updated_at)
  `;

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    await conn.query('SET FOREIGN_KEY_CHECKS=0');
    for (const d of mealDays) {
      await conn.query(insertMealDay, [
        d.id,
        d.day_number,
        d.label || null,
        d.created_at || null,
        d.updated_at || null,
      ]);
    }

    // Read from SQLite: meals
    const meals = await new Promise((resolve, reject) => {
      const all = [];
      db.each(
        `SELECT id, meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at FROM meals`,
        (err, row) => (err ? reject(err) : all.push(row)),
        (err) => (err ? reject(err) : resolve(all))
      );
    });
    console.log(`[migrate] Found ${meals.length} meals rows in SQLite.`);

    const insertMeal = `
      INSERT INTO meals (id, meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        meal_day_id = VALUES(meal_day_id),
        type = VALUES(type),
        title = VALUES(title),
        ingredients = VALUES(ingredients),
        steps = VALUES(steps),
        is_detox = VALUES(is_detox),
        created_at = VALUES(created_at),
        updated_at = VALUES(updated_at)
    `;

    let i = 0;
    for (const m of meals) {
      await conn.query(insertMeal, [
        m.id,
        m.meal_day_id,
        String(m.type || '').toLowerCase(),
        m.title || 'Meal',
        m.ingredients || null,
        m.steps || null,
        m.is_detox ? 1 : 0,
        m.created_at || null,
        m.updated_at || null,
      ]);
      i++;
      if (i % 500 === 0) console.log(`[migrate] Inserted ${i}/${meals.length} meals...`);
    }

    await conn.commit();
    await conn.query('SET FOREIGN_KEY_CHECKS=1');
    console.log(`[migrate] Migration complete. meal_days=${mealDays.length}, meals=${meals.length}.`);
  } catch (e) {
    await conn.rollback();
    console.error('[migrate] Migration failed:', e);
    process.exit(1);
  } finally {
    conn.release();
    db.close();
  }
}

run().catch((e) => {
  console.error(e);
  process.exit(1);
});
