import { Redis } from "@upstash/redis";

export default async function handler(req, res) {
  res.setHeader("Cache-Control", "no-store");
  if (req.method !== "POST") {
    res.setHeader("Allow", "POST");
    return res.status(405).json({ error: "Method not allowed" });
  }

  // Protect this administrative endpoint with a server-side shared secret.
  const expected = process.env.ADMIN_ACTION_SECRET || "";
  const supplied = req.headers["x-admin-action-secret"] || "";
  if (!expected || supplied !== expected) {
    return res.status(401).json({ error: "Unauthorized" });
  }

  try {
    const redis = Redis.fromEnv();
    await redis.del("last-exit:sketchfab:admin-token");
    return res.status(200).json({ connected: false });
  } catch (error) {
    console.error("Sketchfab disconnect error:", error.message);
    return res.status(503).json({ error: "Could not disconnect Sketchfab." });
  }
}
