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
  "downloads.html"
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
  "computer-agent.html": "text/html; charset=utf-8",
  "port8080.html": "text/html; charset=utf-8",
  "ollama.html": "text/html; charset=utf-8",
  "MAC-BUILD.md": "text/markdown; charset=utf-8",
};

function getFileSet(pathname) {
  // Normalize: Cloudflare Pages "Pretty URLs" strips .html
  if (pathname.endsWith(".html")) {
    pathname = pathname.slice(0, -5);
  }
  // Also handle root
  if (pathname === "" || pathname === "/") {
    return PORTAL_FILES;
  }
  // Check portal files (without .html since we just normalized)
  if (
    pathname === "index" ||
    pathname === "computer-agent" ||
    pathname === "port8080" ||
    pathname === "ollama"
  ) {
    return PORTAL_FILES;
  }
  return LEGACY_FILES;
}

export default {
  async fetch(request) {
    const url = new URL(request.url);
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method not allowed", {
        status: 405,
        headers: { Allow: "GET, HEAD" },
      });
    }

    let file = url.pathname === "/" ? "index.html" : url.pathname.slice(1);
    try {
      file = decodeURIComponent(file);
    } catch {
      return new Response("Not found", { status: 404 });
    }

    const fileSet = getFileSet(url.pathname);
    if (!fileSet.has(file)) return new Response("Not found", { status: 404 });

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
        "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; script-src 'self' 'unsafe-inline'; connect-src 'self' https://api.github.com; object-src 'none'; base-uri 'self'; frame-ancestors 'none'",
    });

    return new Response(request.method === "HEAD" ? null : response.body, {
      status: 200,
      headers,
    });
  },
};