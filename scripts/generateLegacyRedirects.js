const fs = require('fs');
const path = require('path');

const publicDir = path.join(__dirname, '../public');
const redirectsFile = path.join(__dirname, '../_redirects');
const teamDir = path.join(publicDir, 'team');
const enDir = path.join(publicDir, 'en');
const enTeamDir = path.join(enDir, 'team');

function createRedirectHtml(targetUrl) {
  return `<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8">
    <title>Redirecting...</title>
    <link rel="canonical" href="${targetUrl}">
    <meta http-equiv="refresh" content="0; url=${targetUrl}">
    <script>window.location.replace("${targetUrl}");</script>
  </head>
  <body>
    <p>Redirecting to <a href="${targetUrl}">${targetUrl}</a>...</p>
  </body>
</html>
`;
}

function writeStaticRedirect(fromPath, targetUrl) {
  const normalizedFrom = fromPath.replace(/^\/+|\/+$/g, '');
  const normalizedTarget = targetUrl.replace(/^\/+|\/+$/g, '');
  if (!normalizedFrom || normalizedFrom === normalizedTarget) {
    return;
  }

  const destDir = path.join(publicDir, normalizedFrom);
  if (!fs.existsSync(destDir)) {
    fs.mkdirSync(destDir, { recursive: true });
  }
  fs.writeFileSync(path.join(destDir, 'index.html'), createRedirectHtml(targetUrl));
}

// 1. Pastikan /en/ redirect ke /
if (!fs.existsSync(enDir)) {
  fs.mkdirSync(enDir, { recursive: true });
}
fs.writeFileSync(path.join(enDir, 'index.html'), createRedirectHtml('/'));

// 2. Pastikan /en/team/ redirect ke /team/
if (!fs.existsSync(enTeamDir)) {
  fs.mkdirSync(enTeamDir, { recursive: true });
}
fs.writeFileSync(path.join(enTeamDir, 'index.html'), createRedirectHtml('/team/'));

// 3. Untuk setiap slug di public/team, generate public/en/team/<slug>/index.html
if (fs.existsSync(teamDir)) {
  const items = fs.readdirSync(teamDir, { withFileTypes: true });
  for (const item of items) {
    if (item.isDirectory() && item.name !== 'page') {
      const slug = item.name;
      const targetSlugDir = path.join(enTeamDir, slug);
      if (!fs.existsSync(targetSlugDir)) {
        fs.mkdirSync(targetSlugDir, { recursive: true });
      }
      fs.writeFileSync(
        path.join(targetSlugDir, 'index.html'),
        createRedirectHtml(`/team/${slug}/`)
      );
    }
  }
}

// 4. Generate static HTML redirect fallback untuk seluruh rule non-wildcard di _redirects
let customRedirectCount = 0;
if (fs.existsSync(redirectsFile)) {
  const lines = fs.readFileSync(redirectsFile, 'utf8').split(/\r?\n/);
  for (const rawLine of lines) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;

    const parts = line.split(/\s+/);
    if (parts.length < 2) continue;

    const from = parts[0];
    const to = parts[1];
    const status = (parts[2] || '301').replace(/!$/, '');

    if ((status === '301' || status === '302') && !from.includes('*')) {
      writeStaticRedirect(from, to);
      customRedirectCount++;
    }
  }
}

console.log(`Legacy /en/ and ${customRedirectCount} _redirects HTML fallbacks generated successfully.`);
