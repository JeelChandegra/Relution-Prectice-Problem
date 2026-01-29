export type TokenBucket = {
  tokens: number
  lastRefill: number
}

export type UserState = {
  bucket: TokenBucket
  strikes: number
  bannedUntil?: number
}
