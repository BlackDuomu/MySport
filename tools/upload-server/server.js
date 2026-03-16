const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.PORT || 3000);
const HOST = process.env.HOST || '0.0.0.0';
const OUTPUT_DIR = process.env.OUTPUT_DIR || path.join(__dirname, 'uploads');

if (!fs.existsSync(OUTPUT_DIR)) {
  fs.mkdirSync(OUTPUT_DIR, { recursive: true });
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on('data', (chunk) => chunks.push(chunk));
    req.on('end', () => {
      try {
        const raw = Buffer.concat(chunks).toString('utf8');
        resolve(JSON.parse(raw));
      } catch (err) {
        reject(err);
      }
    });
    req.on('error', reject);
  });
}

function handleHealth(_req, res) {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ ok: true, port: PORT }));
}

async function handleUpload(req, res) {
  try {
    const payload = await readJsonBody(req);
    const sessionId = payload?.data?.sessionId || `unknown-${Date.now()}`;
    const filePath = path.join(OUTPUT_DIR, `${sessionId}.json`);

    fs.writeFileSync(filePath, JSON.stringify(payload, null, 2), 'utf8');

    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ ok: true, savedAt: filePath }));
  } catch (err) {
    res.writeHead(400, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ ok: false, error: String(err) }));
  }
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'GET' && req.url === '/health') {
    return handleHealth(req, res);
  }

  if (req.method === 'POST' && req.url === '/upload') {
    return handleUpload(req, res);
  }

  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ ok: false, error: 'not found' }));
});

server.listen(PORT, HOST, () => {
  console.log(`Upload server listening on http://${HOST}:${PORT}`);
  console.log(`Saving files to ${OUTPUT_DIR}`);
});

