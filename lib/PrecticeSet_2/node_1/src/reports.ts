import { Router } from "express";
import { pool } from "./db";

const router = Router();

router.get("/records", async (req, res) => {
  const role = req.query.role as string;

  if (!role) {
    return res.status(400).json({ error: "role is required" });
  }

  let query = "";

  switch (role) {
    case "admin":
      query = "SELECT * FROM records";
      break;
    case "manager":
      query = "SELECT id, name, price, sold, profit FROM records";
      break;
    case "salesman":
      query = "SELECT id, name, price FROM records  ";
      break;
    default:
      return res.status(403).json({ error: "invalid role" });
  }

  const result = await pool.query(query);
  res.json(result.rows);
});

export default router;
