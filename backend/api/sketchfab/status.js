import { Redis } from "@upstash/redis";

export default async function handler(req, res) {
  res.setHeader("Cache-Control", "no-store");
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    return res.status(405).json({ error: "Method not allowed" });
  }

  try {
    const redis = Redis.fromEnv();
    const connected = await redis.exists("last-exit:sketchfab:admin-token");
    return res.status(200).json({ connected: Boolean(connected) });
  } catch (error) {
    console.error("Sketchfab status error:", error.message);
    return res.status(503).json({ connected: false, configured: false });
  }
}
