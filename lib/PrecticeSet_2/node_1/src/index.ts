import express from "express";

import recordsRoute from "./reports";
import { insertItem } from "./additems";
const app = express();
const PORT = 3000;



app.use(express.json());
app.use(recordsRoute);



app.post("/items", async (req, res) => {
  try {
    const { name, price, stock, sold, profit } = req.body;

    if (!name || price == null || stock == null || sold == null || profit == null) {
      return res.status(400).json({
        error: "name, price, stock, sold, profit are required",
      });
    }

    if (price < 0 || stock < 0 || sold < 0 || profit < 0) {
      return res.status(400).json({
        error: "price and stock must be >= 0",
      });
    }

    const item = await insertItem(name, price, stock, sold, profit);
    res.status(201).json(item);
  } catch (err: any) {
    res.status(500).json({ error: err.message });
  }
});


app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
