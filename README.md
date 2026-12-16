# Port8080 website

This is the website source for [port8080.dpdns.org](https://port8080.dpdns.org/). Cloudflare Worker `port8080repo` serves the portal files from the `main` branch of this repository. Site edits become available after the Worker’s short cache expires; no GitHub Pages project or build step is needed. The portal links to [Puppet Master Light](https://puppet-master-light-site.onrender.com/), a browser-based app with an embedded web browser and an AI sidebar.

## Downloads

The page provides platform-aware Puppet Master packages and reads the latest public GitHub Release to enable Remote Desktop download buttons when matching assets are attached:

- `Port8080-macOS-arm64.dmg` (Apple silicon)
- `Port8080-macOS-x64.dmg` (Intel)
- `Port8080-Windows-x64.zip`

Puppet Master packages are stored in `downloads/`, including Chromebook Linux builds and developer builds with GUI logs. Remote Desktop buttons stay disabled until their release assets exist.

## Cloudflare Worker

`_worker.js` is the Worker entrypoint. It serves only the five public site files in this folder by fetching them from this repository’s `main` branch. The live Worker script can be updated through Cloudflare’s Worker API or `wrangler deploy` while keeping the existing `port8080repo` route.
