import { Request, Response, NextFunction } from "express"


interface TokenBucket {
  tokens: number
  lastRefill: number
}

interface UserState {
  bucket: TokenBucket
  strikes: number
  bannedUntil?: number
}


const CAPACITY = 2                // max requests
const REFILL_RATE = 1 / 5           // 1 token every 5 sec
const MAX_STRIKES = 3               // violations before ban
const BAN_TIME_MS = 60 * 1000       // 1 minute ban


const users = new Map<string, UserState>()

function createBucket(): TokenBucket {
  return {
    tokens: CAPACITY,
    lastRefill: Date.now()
  }
}

export function rateLimiter(
  req: Request,
  res: Response,
  next: NextFunction
) {
 
  const userId = req.header("x-user-id")

  if (!userId) {
    return res.status(400).json({
      error: "User ID missing"
    })
  }

  let user = users.get(userId)

  // First-time user
  if (!user) {
    user = {
      bucket: createBucket(),
      strikes: 0
    }
    users.set(userId, user)
  }

  const now = Date.now()

  
  if (user.bannedUntil && now < user.bannedUntil) {
    return res.status(403).json({
      error: "User is temporarily banned",
      bannedUntil: new Date(user.bannedUntil)
    })
  }

  if (user.bannedUntil && now >= user.bannedUntil) {
    user.bannedUntil = undefined
    user.strikes = 0
  }

 
  const elapsedSeconds =
    (now - user.bucket.lastRefill) / 1000

  const refill = elapsedSeconds * REFILL_RATE

  user.bucket.tokens = Math.min(
    CAPACITY,
    user.bucket.tokens + refill
  )

  user.bucket.lastRefill = now

  
  if (user.bucket.tokens < 1) {
    user.strikes += 1

   
    if (user.strikes >= MAX_STRIKES) {
      user.bannedUntil = now + BAN_TIME_MS
      user.strikes = 0

      return res.status(403).json({
        error: "Too many violations. You are banned."
      })
    }

    return res.status(429).json({
      error: "Rate limit exceeded",
      strikesLeft: MAX_STRIKES - user.strikes
    })
  }

 
  user.bucket.tokens -= 1
  user.strikes = 0  
  next()
}