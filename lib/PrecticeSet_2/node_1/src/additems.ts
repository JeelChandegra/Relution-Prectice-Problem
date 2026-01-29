import { pool } from "./db";

export async function insertItem(
  name: string,
  price: number,
  stock: number,
  sold: number,
  profit: number    

) {
  const query = `
    INSERT INTO records (name, price, stock, sold, profit)
    VALUES ($1, $2, $3, $4, $5)
    RETURNING id, name, price, stock, sold, profit
  `;

  const result = await pool.query(query, [name, price, stock, sold, profit]);
  return result.rows[0];
}
