/* Andek — client-side throttle helper (demo/LocalAdapter grade).
   Mirrors the server contract of rate_limit_hit() in migration 0006:
   fixed-window counters per bucket+key. On the server this is enforced
   by Postgres; on the client it is defense-in-depth only. */
export function createRateLimiter(store) {
  const mem = store || new Map();
  function hit(bucket, key, max, windowMs, now = Date.now()) {
    const w = Math.floor(now / windowMs);
    const k = bucket + "|" + key + "|" + w;
    const n = (mem.get(k) || 0) + 1;
    mem.set(k, n);
    return n <= max;
  }
  function waitSeconds(bucket, key, windowMs, now = Date.now()) {
    return Math.ceil(((Math.floor(now / windowMs) + 1) * windowMs - now) / 1000);
  }
  return { hit, waitSeconds };
}

export const LIMITS = {
  trackOrder: { max: 5, windowMs: 60_000 },
  contactSubmit: { max: 3, windowMs: 60_000 },
  complaintSubmit: { max: 3, windowMs: 60_000 },
  adminPin: { max: 5, windowMs: 60_000 },
};
