const REPOSITORY = "webdev99-cyber/port8080repo";
const BRANCH = "main";

// Files served by the portal
const PORTAL_FILES = new Set([
  "index.html",
  "styles.css",
  "app.js",
  "site-config.json",
  "favicon.svg",
  "computer-agent.html",
  "port8080.html",
  "ollama.html",
  "downloads.html",
  "puppet-master-light.html",
  "game.html",
  "puppet-show-logo.png",
  "puppet-master-logo.png",
  "downloads/computer-agent.zip",
  "downloads/computer-agent-macos.zip",
  "downloads/computer-agent-windows.zip",
  "downloads/computer-agent-linux.zip",
  "downloads/computer-agent-chromebook.zip",
  "downloads/computer-agent-windows.bat",
  "downloads/computer-agent-windows-beta.bat",
  "downloads/computer-agent-macos-beta.zip",
  "downloads/computer-agent-windows-beta.zip",
  "downloads/computer-agent-linux-beta.zip",
  "downloads/computer-agent-chromebook-beta.zip"
]);

// Legacy set (original single-tool site)
const LEGACY_FILES = new Set([
  "index.html",
  "styles.css",
  "app.js",
  "site-config.json",
  "favicon.svg",
  "MAC-BUILD.md",
]);

const TYPES = {
  "index.html": "text/html; charset=utf-8",
  "styles.css": "text/css; charset=utf-8",
  "app.js": "text/javascript; charset=utf-8",
  "site-config.json": "application/json; charset=utf-8",
  "favicon.svg": "image/svg+xml",
  "downloads.html": "text/html; charset=utf-8",
  "puppet-master-light.html": "text/html; charset=utf-8",
  "game.html": "text/html; charset=utf-8",
  "puppet-show-logo.png": "image/png",
  "puppet-master-logo.png": "image/png",
  "downloads/computer-agent.zip": "application/zip",
  "downloads/computer-agent-macos.zip": "application/zip",
  "downloads/computer-agent-windows.zip": "application/zip",
  "downloads/computer-agent-linux.zip": "application/zip",
  "downloads/computer-agent-chromebook.zip": "application/zip",
  "downloads/computer-agent-windows.bat": "application/octet-stream",
  "downloads/computer-agent-windows-beta.bat": "application/octet-stream",
  "downloads/computer-agent-macos-beta.zip": "application/zip",
  "downloads/computer-agent-windows-beta.zip": "application/zip",
  "downloads/computer-agent-linux-beta.zip": "application/zip",
  "downloads/computer-agent-chromebook-beta.zip": "application/zip",
  "computer-agent.html": "text/html; charset=utf-8",
  "port8080.html": "text/html; charset=utf-8",
  "ollama.html": "text/html; charset=utf-8",
  "MAC-BUILD.md": "text/markdown; charset=utf-8",
};

export default {
  async fetch(request) {
    const url = new URL(request.url);
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method not allowed", {
        status: 405,
        headers: { Allow: "GET, HEAD" },
      });
    }

    let file = url.pathname.replace(/^\/+|\/+$/g, "");
    try {
      file = decodeURIComponent(file);
    } catch {
      return new Response("Not found", { status: 404 });
    }

    if (file === "") file = "index.html";
    else if (!file.includes(".")) file += ".html";
    if (!PORTAL_FILES.has(file)) return new Response("Not found", { status: 404 });

    const upstream = `https://raw.githubusercontent.com/${REPOSITORY}/${BRANCH}/${file}`;
    const response = await fetch(upstream, {
      cf: { cacheTtl: file === "site-config.json" ? 0 : 60 },
    });
    if (!response.ok) return new Response("Site file unavailable", { status: 502 });

    const contentType = TYPES[file] || "text/html; charset=utf-8";
    const cacheControl =
      file === "site-config.json" ? "no-store" : "public, max-age=60";

    const headers = new Headers({
      "Content-Type": contentType,
      "Cache-Control": cacheControl,
      "X-Content-Type-Options": "nosniff",
      "Referrer-Policy": "strict-origin-when-cross-origin",
      "X-Frame-Options": "DENY",
      "Content-Security-Policy":
        "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; script-src 'self' 'unsafe-inline'; connect-src 'self' https://api.github.com https://api.anthropic.com https://api.openai.com https://generativelanguage.googleapis.com https://openrouter.ai http://localhost:11434 http://127.0.0.1:11434; object-src 'none'; base-uri 'self'; frame-ancestors 'none'",
    });

    return new Response(request.method === "HEAD" ? null : response.body, {
      status: 200,
      headers,
    });
  },
};
