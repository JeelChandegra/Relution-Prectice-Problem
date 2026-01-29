import express from "express"
import { rateLimiter } from "./rateLimiter"

const app = express()

app.use(express.json())

// Apply rate limiter
app.use(rateLimiter)

app.get("/api", (req, res) => {
  res.json({
    message: "Request allowed"
  })
})

app.listen(3000, () => {
  console.log("Server running on port 3000")
})
