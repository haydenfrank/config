#!/usr/bin/env bash
set -euo pipefail

if ! pgrep -x spotify >/dev/null; then
	exec spicetify apply
fi

spicetify refresh --no-restart

node --input-type=module <<'NODE'
const targetsResponse = await fetch("http://127.0.0.1:9222/json/list");
if (!targetsResponse.ok) {
  throw new Error(`Spotify DevTools returned HTTP ${targetsResponse.status}`);
}

const targets = await targetsResponse.json();
const spotifyPage = targets.find(({ type, url }) =>
  type === "page" && url.startsWith("https://xpui.app.spotify.com/")
);
if (!spotifyPage) {
  throw new Error("Spotify UI page not found on DevTools port 9222");
}

const socket = new WebSocket(spotifyPage.webSocketDebuggerUrl);
try {
  await new Promise((resolve, reject) => {
    const timeout = setTimeout(() => reject(new Error("Spotify DevTools connection timed out")), 5000);
    socket.addEventListener("open", resolve, { once: true });
    socket.addEventListener("error", () => reject(new Error("Could not connect to Spotify DevTools")), { once: true });
    socket.addEventListener("open", () => clearTimeout(timeout), { once: true });
  });

  await new Promise((resolve, reject) => {
    const timeout = setTimeout(() => reject(new Error("Spotify did not acknowledge the reload")), 5000);
    socket.addEventListener("message", event => {
      const message = JSON.parse(event.data);
      if (message.id !== 1) return;

      clearTimeout(timeout);
      if (message.error) reject(new Error(JSON.stringify(message.error)));
      else resolve();
    });
    socket.send(JSON.stringify({
      id: 1,
      method: "Page.reload",
      params: { ignoreCache: true }
    }));
  });
} finally {
  if (socket.readyState === WebSocket.OPEN) socket.close();
}

console.log("Reloaded Spotify with the updated Spicetify theme.");
NODE
