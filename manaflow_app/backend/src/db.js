const mysql = require('mysql2/promise');

let pool;

function getPool() {
  if (!pool) {
    const {
      MYSQL_HOST = '127.0.0.1',
      MYSQL_PORT = '3307',
      MYSQL_USER = 'root',
      MYSQL_PASSWORD = 'password',
      MYSQL_DATABASE = 'manaflow',
      MYSQL_CONN_LIMIT = '10',
    } = process.env;

    pool = mysql.createPool({
      host: MYSQL_HOST,
      port: Number(MYSQL_PORT),
      user: MYSQL_USER,
      password: MYSQL_PASSWORD,
      database: MYSQL_DATABASE,
      waitForConnections: true,
      connectionLimit: Number(MYSQL_CONN_LIMIT),
      queueLimit: 0,
      timezone: 'Z',
      dateStrings: false,
    });
  }
  return pool;
}

module.exports = { getPool };
