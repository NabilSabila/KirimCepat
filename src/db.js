const mysql = require('mysql2/promise');

// Azure MySQL Flexible mewajibkan TLS; lokal/VM tidak (DB_SSL kosong).
const dbSsl = () => (process.env.DB_SSL === 'true' ? { minVersion: 'TLSv1.2' } : undefined);

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  ssl: dbSsl(),
  waitForConnections: true,
  connectionLimit: 10,
});

async function ping() {
  await pool.query('SELECT 1');
}

module.exports = { pool, ping, dbSsl };