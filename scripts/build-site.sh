#!/bin/bash
# Regenerates docs/ (served by GitHub Pages) from site/index.html. Run after editing the landing page.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p docs
{
  cat <<'HEAD'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="description" content="Headroom shows the 5-hour and weekly limits of every Claude and ChatGPT account you use, in your Mac menu bar, and tells you which one to open next.">
<meta property="og:title" content="Headroom: know which AI has room left">
<meta property="og:description" content="Claude and ChatGPT plan limits for every account, in your Mac menu bar. Free and open source.">
<meta property="og:image" content="https://getheadroom.run/icon.png">
<link rel="icon" href="icon.png">
<link rel="canonical" href="https://getheadroom.run/">
<meta property="og:url" content="https://getheadroom.run/">
<meta name="twitter:card" content="summary">
<script defer data-website-id="dfid_vVYRyjT4xcvBE0Tzkl1ve" data-domain="getheadroom.run" src="https://datafa.st/js/script.js"></script>
<style>body{margin:0}</style>
</head>
<body>
HEAD
  cat site/index.html
  printf '\n</body>\n</html>\n'
} > docs/index.html
cp branding/icon-1024.png docs/icon.png
touch docs/.nojekyll
echo "getheadroom.run" > docs/CNAME
echo "docs/ updated"
