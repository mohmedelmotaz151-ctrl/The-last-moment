import {
  createHmac,
  timingSafeEqual,
  createCipheriv,
  randomBytes
} from "node:crypto";
import { Redis } from "@upstash/redis";

function getCookie(req, name) {
  const header = req.headers.cookie || "";
  for (const part of header.split(";")) {
    const item = part.trim();
    const index = item.indexOf("=");
    if (index > -1 && item.slice(0, index) === name) {
      return decodeURIComponent(item.slice(index + 1));
    }
  }
  return null;
}

function safeEqual(a, b) {
  const left = Buffer.from(a || "");
  const right = Buffer.from(b || "");
  return left.length === right.length && timingSafeEqual(left, right);
}

function encryptJson(value) {
  const key = Buffer.from(process.env.TOKEN_ENCRYPTION_KEY || "", "hex");
  if (key.length !== 32) throw new Error("TOKEN_ENCRYPTION_KEY must be 64 hex characters");
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", key, iv);
  const encrypted = Buffer.concat([
    cipher.update(JSON.stringify(value), "utf8"),
    cipher.final()
  ]);
  const tag = cipher.getAuthTag();
  return [iv, tag, encrypted].map(part => part.toString("base64")).join(".");
}

function htmlPage(title, message, success = false) {
  const color = success ? "#16a34a" : "#dc2626";
  return `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title><body style="margin:0;background:#0b1220;color:#fff;font:16px system-ui;display:grid;min-height:100vh;place-items:center"><main style="max-width:520px;margin:24px;padding:32px;border:1px solid #263449;border-radius:18px;background:#111c2e"><h1 style="color:${color}">${title}</h1><p>${message}</p><p>You can close this browser window and return to LAST EXIT.</p></main></body></html>`;
}

export default async function handler(req, res) {
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    return res.status(405).send("Method not allowed");
  }

  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Set-Cookie", "sf_oauth_state=; Path=/api/sketchfab; HttpOnly; Secure; SameSite=Lax; Max-Age=0");

  try {
    const code = typeof req.query.code === "string" ? req.query.code : "";
    const returnedState = typeof req.query.state === "string" ? req.query.state : "";
    const cookieValue = getCookie(req, "sf_oauth_state") || "";
    const [savedState, savedSignature] = cookieValue.split(".");
    const stateSecret = process.env.OAUTH_STATE_SECRET || "";
    const expectedSignature = createHmac("sha256", stateSecret).update(savedState || "").digest("hex");

    if (!code || !returnedState || !savedState || !savedSignature ||
        !safeEqual(returnedState, savedState) ||
        !safeEqual(savedSignature, expectedSignature)) {
      return res.status(400).send(htmlPage("Authorization failed", "The OAuth state could not be verified. Please try connecting again."));
    }

    if (req.query.error) {
      return res.status(400).send(htmlPage("Authorization not completed", "Sketchfab did not authorize this connection."));
    }

    const form = new URLSearchParams({
      grant_type: "authorization_code",
      code,
      client_id: process.env.SKETCHFAB_CLIENT_ID || "",
      client_secret: process.env.SKETCHFAB_CLIENT_SECRET || "",
      redirect_uri: process.env.SKETCHFAB_REDIRECT_URI || ""
    });

    const tokenResponse = await fetch("https://sketchfab.com/oauth2/token/", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: form
    });

    const tokenData = await tokenResponse.json();
    if (!tokenResponse.ok || !tokenData.access_token) {
      console.error("Sketchfab token exchange failed:", tokenData.error || tokenResponse.status);
      return res.status(502).send(htmlPage("Connection failed", "Sketchfab could not complete authorization. Check the app credentials and redirect URI."));
    }

    const redis = Redis.fromEnv();
    const encrypted = encryptJson({
      access_token: tokenData.access_token,
      refresh_token: tokenData.refresh_token || null,
      token_type: tokenData.token_type || "Bearer",
      expires_in: tokenData.expires_in || null,
      saved_at: Date.now()
    });

    await redis.set("last-exit:sketchfab:admin-token", encrypted);
    return res.status(200).send(htmlPage("Sketchfab connected", "Your Sketchfab account is now securely connected to LAST EXIT.", true));
  } catch (error) {
    console.error("Sketchfab callback error:", error.message);
    return res.status(500).send(htmlPage("Connection error", "The server could not finish the connection. Check the server configuration and try again."));
  }
}
