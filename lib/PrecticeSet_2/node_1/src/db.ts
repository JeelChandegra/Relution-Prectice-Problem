import { Pool } from "pg";

export const pool = new Pool({
  host: "localhost",
  port: 5000,
  user: "app_user",
  password: "105512",
  database: "pos_reports",
  max: 10,              // connection pool size
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});
