import { pool } from "../db";

async function initDb() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id SERIAL PRIMARY KEY,
      name TEXT NOT NULL,
      role TEXT NOT NULL,
      created_at TIMESTAMP NOT NULL DEFAULT NOW(),
      CONSTRAINT role_check
        CHECK (role IN ('admin', 'manager', 'salesman'))
    )
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS records (
      id SERIAL PRIMARY KEY,
      name TEXT NOT NULL,
      price NUMERIC(10,2) NOT NULL,
      stock INT NOT NULL CHECK (stock >= 0),
      sold INT NOT NULL DEFAULT 0 CHECK (sold >= 0),
      profit NUMERIC(12,2) NOT NULL DEFAULT 0,
      created_at TIMESTAMP NOT NULL DEFAULT NOW()
    )
  `);

  console.log("Tables created");
  await pool.end();
}

initDb();
