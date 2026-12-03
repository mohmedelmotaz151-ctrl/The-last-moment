import { randomBytes, createHmac } from "node:crypto";

function required(name) {
  const value = process.env[name];
  if (!value) throw new Error(`Missing environment variable: ${name}`);
  return value;
}

export default function handler(req, res) {
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    return res.status(405).json({ error: "Method not allowed" });
  }

  try {
    const clientId = required("SKETCHFAB_CLIENT_ID");
    const redirectUri = required("SKETCHFAB_REDIRECT_URI");
    const secret = required("OAUTH_STATE_SECRET");

    const state = randomBytes(32).toString("hex");
    const signature = createHmac("sha256", secret).update(state).digest("hex");
    const cookie = `${state}.${signature}`;

    res.setHeader("Set-Cookie",
      `sf_oauth_state=${cookie}; Path=/api/sketchfab; HttpOnly; Secure; SameSite=Lax; Max-Age=600`
    );
    res.setHeader("Cache-Control", "no-store");

    const url = new URL("https://sketchfab.com/oauth2/authorize/");
    url.searchParams.set("response_type", "code");
    url.searchParams.set("client_id", clientId);
    url.searchParams.set("redirect_uri", redirectUri);
    url.searchParams.set("state", state);

    return res.redirect(302, url.toString());
  } catch (error) {
    console.error("Sketchfab login configuration error:", error.message);
    return res.status(500).json({ error: "Sketchfab login is not configured yet." });
  }
}
