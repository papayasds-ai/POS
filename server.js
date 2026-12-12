const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');
const url = require('url');
const crypto = require('crypto');
const { execFile } = require('child_process');
const { promisify } = require('util');
const execFileAsync = promisify(execFile);
const EventEmitter = require('events');

const remotePrintEmitter = new EventEmitter();

const ROOT = __dirname;
const APP = path.join(ROOT, 'app');
const PORT = 3777;
const STATE_DIR = process.env.POS_STATE_DIR || ROOT;
const STATE = path.join(STATE_DIR, 'state.json');
const PAIRING = path.join(STATE_DIR, 'pairing.json');
const GITHUB_DATA_REPO = 'papayasds-ai/RestaurantPOS-Data';
const GITHUB_DATA_PATH = 'RestaurantPOS-data.json';

let githubSyncTimer = null;
let githubSyncBusy = false;
const githubSyncStatus = { ok: false, message: 'Waiting for first sync.', updatedAt: 0 };

try { fs.mkdirSync(STATE_DIR, { recursive: true }); } catch (e) {}
try {
  if (STATE_DIR !== ROOT && !fs.existsSync(STATE) && fs.existsSync(path.join(ROOT, 'state.json'))) {
    fs.copyFileSync(path.join(ROOT, 'state.json'), STATE);
  }
} catch (e) { console.log('state migration err', e.message); }

let pairToken = '';
try { pairToken = JSON.parse(fs.readFileSync(PAIRING, 'utf8')).token || ''; } catch (e) {}
if (!pairToken) {
  pairToken = crypto.randomBytes(32).toString('base64url');
  try { fs.writeFileSync(PAIRING + '.tmp', JSON.stringify({ token: pairToken }), { mode: 0o600 }); fs.renameSync(PAIRING + '.tmp', PAIRING); } catch (e) { console.log('pairing key save err', e.message); }
}

let state = {
  tables: [],
  menu: [],
  waiters: [],
  orders: [],
  printers: [],
  settings: {
    restaurantName: 'My Restaurant',
    wifiName: '',
    wifiPassword: '',
    theme: 'light',
    taxRate: 0,
    language: 'en',
    autoPrint: true,
    autoPrintKitchen: false
  }
};

try { if (fs.existsSync(STATE)) state = Object.assign(state, JSON.parse(fs.readFileSync(STATE, 'utf8'))); } catch (e) {}
if (!state.tables.length) state.tables = [{ id: 't1', name: 'Table 1' }, { id: 't2', name: 'Table 2' }, { id: 't3', name: 'Table 3' }, { id: 't4', name: 'Table 4' }];
if (!state.waiters.length) state.waiters = [{ id: 'w1', name: 'Alice', pin: '1111' }, { id: 'w2', name: 'Bob', pin: '2222' }];
if (!state.menu.length) state.menu = [
  { id: 'm1', name: 'Burger', price: 12, category: 'Mains' },
  { id: 'm2', name: 'Fries', price: 5, category: 'Sides' },
  { id: 'm3', name: 'Salad', price: 8, category: 'Starters' },
  { id: 'm4', name: 'Cola', price: 3, category: 'Drinks' },
  { id: 'm5', name: 'Cake', price: 6, category: 'Desserts' }
];
if (!state.printers) state.printers = [];

function save() {
  try {
    const tmp = STATE + '.tmp';
    fs.writeFileSync(tmp, JSON.stringify(state));
    fs.renameSync(tmp, STATE);
  } catch (e) { console.log('save err', e.message); }
}

function ghCommand() {
  const packaged = process.resourcesPath && path.join(process.resourcesPath, 'gh', 'gh.exe');
  const local = path.join(ROOT, '.tools', 'gh', 'bin', 'gh.exe');
  if (packaged && fs.existsSync(packaged)) return packaged;
  if (fs.existsSync(local)) return local;
  return process.platform === 'win32' ? 'gh.exe' : 'gh';
}

async function runGh(args) {
  // Validate args against allowlist to prevent command injection
  const allowedArgs = new Set([
    'repo', 'view', 'api', '--json', '--jq', '--input', '--method', 'PUT',
    '--header', '--field', '--raw-field', '-X', '-H', '-F', '-f'
  ]);
  for (const arg of args) {
    if (arg.startsWith('-') && !allowedArgs.has(arg) && !/^--(json|jq|input|method|header|field|raw-field)=/.test(arg)) {
      throw new Error(`Disallowed gh argument: ${arg}`);
    }
    if (!arg.startsWith('-') && !['repo', 'view', 'api', 'PUT', 'GET', 'POST', 'DELETE', 'PATCH'].includes(arg)) {
      // Allow repo names, paths, etc. but log for audit
      console.log('[gh] non-flag arg:', arg);
    }
  }
  return (await execFileAsync(ghCommand(), args, { windowsHide: true, timeout: 45000, maxBuffer: 2 * 1024 * 1024 })).stdout.trim();
}

async function syncGithub() {
  if (githubSyncBusy) return;
  githubSyncBusy = true;
  let temp = '';
  try {
    const privacy = await runGh(['repo', 'view', GITHUB_DATA_REPO, '--json', 'isPrivate', '--jq', '.isPrivate']);
    if (privacy !== 'true') throw new Error('The configured POS data repository must be private.');
    const endpoint = 'repos/' + GITHUB_DATA_REPO + '/contents/' + GITHUB_DATA_PATH;
    let sha = '';
    try { const remote = JSON.parse(await runGh(['api', endpoint])); sha = remote.sha || ''; } catch (e) { if (!String(e.message).includes('404')) throw e; }
    const envelope = { format: 'RestaurantPOS-GitHub-Sync-v1', updatedAt: Date.now(), state };
    const payload = { message: 'Automatic RestaurantPOS data sync', content: Buffer.from(JSON.stringify(envelope)).toString('base64') };
    if (sha) payload.sha = sha;
    temp = path.join(os.tmpdir(), 'restaurant-pos-github-' + crypto.randomBytes(8).toString('hex') + '.json');
    fs.writeFileSync(temp, JSON.stringify(payload), { mode: 0o600 });
    await runGh(['api', '--method', 'PUT', endpoint, '--input', temp]);
    githubSyncStatus.ok = true;
    githubSyncStatus.message = 'Automatically synced to private GitHub data repository.';
    githubSyncStatus.updatedAt = Date.now();
  } catch (e) {
    githubSyncStatus.ok = false;
    githubSyncStatus.message = String(e.message).includes('not logged') || String(e.message).includes('authentication')
      ? 'Sign in to GitHub on this Windows PC to enable the private backup.'
      : 'GitHub backup paused: ' + e.message.slice(0, 180);
    console.warn('Private GitHub backup failed:', e.message);
  } finally {
    if (temp) try { fs.unlinkSync(temp); } catch (_) {}
    githubSyncBusy = false;
  }
}

let lastManualGithub = 0;

function githubPublic(req) {
  const o = { ...githubSyncStatus };
  o.repo = GITHUB_DATA_REPO;
  return o;
}

function scheduleGithubSync() { clearTimeout(githubSyncTimer); githubSyncTimer = setTimeout(() => syncGithub(), 2500); }

// Order-insensitive (for object keys) comparison so merge results never look "changed" just because key order differs.
function canon(v) {
  if (Array.isArray(v)) return '[' + v.map(canon).join(',') + ']';
  if (v && typeof v === 'object') return '{' + Object.keys(v).filter(k => v[k] !== undefined).sort().map(k => JSON.stringify(k) + ':' + canon(v[k])).join(',') + '}';
  return JSON.stringify(v === undefined ? null : v);
}
function same(a, b) { return canon(a) === canon(b); }
const isIdItem = x => x && typeof x === 'object' && !Array.isArray(x) && x.id != null;
const isPrim = x => x === null || typeof x !== 'object';

function mergeValue(base, proposed, current) {
  if (same(proposed, base)) return current;
  if (same(current, base)) return proposed;
  if (Array.isArray(proposed) && Array.isArray(current) && (base === undefined || Array.isArray(base))) {
    const b0 = base || [];
    if (![...b0, ...proposed, ...current].every(isIdItem)) {
      if ([...b0, ...proposed, ...current].every(isPrim)) {
        const bk = new Set(b0.map(canon)), pk = new Set(proposed.map(canon));
        const removed = new Set([...bk].filter(k => !pk.has(k)));
        const out = current.filter(x => !removed.has(canon(x)));
        const have = new Set(out.map(canon));
        for (const x of proposed) { const k = canon(x); if (!bk.has(k) && !have.has(k)) { out.push(x); have.add(k); } }
        return out;
      }
      return proposed;
    }
    const bm = new Map(b0.map(x => [String(x.id), x])), pm = new Map(proposed.map(x => [String(x.id), x])), cm = new Map(current.map(x => [String(x.id), x]));
    return [...new Set([...b0, ...proposed, ...current].map(x => String(x.id)))].flatMap(id => {
      const b = bm.get(id), p = pm.get(id), c = cm.get(id);
      if (p === undefined) return b === undefined ? [c] : [];
      if (b === undefined) return [c === undefined ? p : mergeValue({}, p, c)];
      if (c === undefined) return same(p, b) ? [] : [p];
      return [mergeValue(b, p, c)];
    });
  }
  const isObj = x => x && typeof x === 'object' && !Array.isArray(x);
  if (isObj(proposed) && isObj(current) && (base === undefined || isObj(base))) {
    const bs = base || {};
    const out = {}; for (const k of new Set([...Object.keys(bs), ...Object.keys(proposed), ...Object.keys(current)])) { const v = mergeValue(bs[k], proposed[k], current[k]); if (v !== undefined) out[k] = v; } return out;
  }
  return proposed;
}

const clients = new Set();
// Snapshot counter: lets a device tell a fresh broadcast from a stale one (clock-based start keeps it increasing across restarts).
let rev = Date.now();

function bcast() {
  const p = 'id: ' + rev + '\nevent: state\ndata: ' + JSON.stringify(state) + '\n\n';
  for (const r of clients) { try { r.write(p); } catch (e) {} }
}

const MIME = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.svg': 'image/svg+xml'
};

function serve(req, res) {
  let p = url.parse(req.url).pathname;
  if (p === '/') p = '/index.html';
  const f = path.join(APP, p);
  // Prevent path traversal
  if (!f.startsWith(APP) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) {
    res.writeHead(404);
    return res.end('404');
  }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(f)] || 'application/octet-stream' });
  fs.createReadStream(f).pipe(res);
}

function body(req) {
  return new Promise((ok, no) => {
    let b = '';
    req.on('data', c => { b += c; if (b.length > 1024 * 1024) { req.destroy(); no(new Error('Payload too large')); } });
    req.on('end', () => { try { ok(b ? JSON.parse(b) : {}); } catch (e) { no(e); } });
    req.on('error', no);
  });
}

// Rate limiting store
const rateLimits = new Map();
function checkRateLimit(ip, endpoint, maxRequests, windowMs) {
  const key = ip + ':' + endpoint;
  const now = Date.now();
  const windowStart = now - windowMs;
  let timestamps = rateLimits.get(key) || [];
  timestamps = timestamps.filter(t => t > windowStart);
  if (timestamps.length >= maxRequests) return false;
  timestamps.push(now);
  rateLimits.set(key, timestamps);
  // Cleanup old entries periodically
  if (rateLimits.size > 10000) {
    for (const [k, v] of rateLimits.entries()) {
      const recent = v.filter(t => t > now - 60000);
      if (recent.length === 0) rateLimits.delete(k);
      else rateLimits.set(k, recent);
    }
  }
  return true;
}

// Validate state structure
function validateState(s) {
  if (!s || typeof s !== 'object') return false;
  const requiredArrays = ['tables', 'menu', 'waiters', 'orders'];
  for (const k of requiredArrays) {
    if (!Array.isArray(s[k])) return false;
    for (const item of s[k]) {
      if (!item || typeof item !== 'object' || !item.id) return false;
    }
  }
  if (!s.settings || typeof s.settings !== 'object') return false;
  if (typeof s.settings.taxRate !== 'number' || s.settings.taxRate < 0 || s.settings.taxRate > 100) return false;
  if (!['light', 'dark'].includes(s.settings.theme)) return false;
  if (!['en', 'fr', 'ar'].includes(s.settings.language)) return false;
  return true;
}

const srv = http.createServer(async (req, res) => {
  const origin = req.headers.origin;
  // Strict CORS - only allow known origins
  const allowedOrigins = new Set([
    'http://127.0.0.1:' + PORT,
    'http://localhost:' + PORT,
    'capacitor://localhost',
    'https://localhost',
    'http://localhost'
  ]);
  if (origin && allowedOrigins.has(origin)) {
    res.setHeader('Access-Control-Allow-Origin', origin);
  }
  res.setHeader('Vary', 'Origin');
  res.setHeader('Access-Control-Allow-Private-Network', 'true');
  res.setHeader('Access-Control-Allow-Methods', 'GET,POST,OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, X-POS-Token');

  if (req.method === 'OPTIONS') { res.writeHead(204); return res.end(); }

  const p = url.parse(req.url).pathname;
  const clientIp = (req.socket.remoteAddress || '').replace(/^::ffff:/, '');

  try {
    // Pairing endpoint - only from localhost
    if (p === '/api/pair' && req.method === 'GET') {
      if (clientIp !== '127.0.0.1' && clientIp !== '::1') {
        res.writeHead(403);
        return res.end('{"error":"Pair from the primary PC"}');
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ token: pairToken }));
    }

    // All other /api/* endpoints require valid pairing token
    if (p.startsWith('/api/') && !['/api/info', '/api/pair', '/api/github/status', '/api/github/sync'].includes(p)) {
      const token = req.headers['x-pos-token'];
      if (token !== pairToken) {
        res.writeHead(401, { 'Content-Type': 'application/json' });
        return res.end('{"error":"Invalid or missing pairing token"}');
      }
    }

    // Rate limiting on state-changing endpoints
    if ((p === '/api/save' || p === '/api/remote-print') && req.method === 'POST') {
      if (!checkRateLimit(clientIp, p, 30, 60000)) { // 30 req/min
        res.writeHead(429, { 'Content-Type': 'application/json' });
        return res.end('{"error":"Rate limit exceeded"}');
      }
    }

    // Rate limiting on SSE (one connection per IP)
    if (p === '/api/events') {
      if (!checkRateLimit(clientIp, '/api/events', 5, 60000)) { // 5 connections/min
        res.writeHead(429, { 'Content-Type': 'application/json' });
        return res.end('{"error":"Rate limit exceeded"}');
      }
    }

    if (p === '/api/state') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify(state));
    }

    if (p === '/api/info') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ role: 'primary', port: PORT, addresses: lanAddresses() }));
    }

    if (p === '/api/github/status' && req.method === 'GET') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify(githubPublic(req)));
    }

    if (p === '/api/github/sync' && req.method === 'POST') {
      if (Date.now() - lastManualGithub > 10000) { lastManualGithub = Date.now(); await syncGithub(); }
      res.writeHead(githubSyncStatus.ok ? 200 : 503, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify(githubPublic(req)));
    }

    if (p === '/api/events') {
      res.writeHead(200, { 'Content-Type': 'text/event-stream', 'Cache-Control': 'no-cache', 'Connection': 'keep-alive' });
      res.write(':ok\n\nid: ' + rev + '\nevent: state\ndata: ' + JSON.stringify(state) + '\n\n');
      clients.add(res);
      const t = setInterval(() => { try { res.write(':p\n\n'); } catch (e) {} }, 20000);
      req.on('close', () => { clearInterval(t); clients.delete(res); });
      return;
    }

    if (p === '/api/print' && req.method === 'POST') {
      const b = await body(req);
      // Validate print request
      if (!b.ip || !b.data || typeof b.port !== 'number') {
        res.writeHead(400);
        return res.end('{"error":"Invalid print request"}');
      }
      return new Promise(resolve => {
        const net = require('net');
        const c = new net.Socket();
        c.setTimeout(5000);
        c.connect(b.port || 9100, b.ip, () => {
          c.write(Buffer.from(b.data, 'base64'), () => { c.end(); res.writeHead(200); res.end('{"ok":true}'); resolve(); });
        });
        c.on('error', e => { res.writeHead(500); res.end(JSON.stringify({ error: e.message })); resolve(); });
        c.on('timeout', () => { c.destroy(); res.writeHead(504); res.end('{"error":"timeout"}'); resolve(); });
      });
    }

    if (p === '/api/save' && req.method === 'POST') {
      const b = await body(req);
      if (!b.state || typeof b.state !== 'object' || !validateState(b.state)) {
        res.writeHead(400);
        return res.end('{"error":"Invalid state"}');
      }
      const next = b.baseState ? mergeValue(b.baseState, b.state, state) : b.state;
      if (!validateState(next)) {
        res.writeHead(400);
        return res.end('{"error":"Merged state validation failed"}');
      }
      if (!same(next, state)) {
        state = next;
        rev = Math.max(rev + 1, Date.now());
        save();
        bcast();
        scheduleGithubSync();
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ ok: true, state, rev }));
    }

    if (p === '/api/remote-print' && req.method === 'POST') {
      const b = await body(req);
      const order = state.orders.find(o => o.id === b.orderId);
      if (!order || order.status !== 'paid' || !order.paidAt) {
        res.writeHead(403);
        return res.end('{"error":"Receipt is available only after payment"}');
      }
      remotePrintEmitter.emit('remote-print', b);
      res.writeHead(200);
      return res.end('{"ok":true}');
    }

    serve(req, res);
  } catch (e) {
    console.error('Server error:', e);
    res.writeHead(500);
    res.end('err');
  }
});

function lanInterfaces() {
  const all = [];
  for (const [name, list] of Object.entries(os.networkInterfaces())) {
    for (const a of (list || [])) {
      if (a.family !== 'IPv4' || a.internal) continue;
      const p = a.address.split('.').map(Number);
      if (p[0] === 10 || (p[0] === 172 && p[1] >= 16 && p[1] <= 31) || (p[0] === 192 && p[1] === 168))
        all.push({ name, address: a.address });
    }
  }
  return all.sort((a, b) => {
    const physical = /wi-?fi|wireless|ethernet/i.test(a.name);
    const other = /wi-?fi|wireless|ethernet/i.test(b.name);
    return Number(other) - Number(physical);
  });
}

function lan() { return lanInterfaces()[0]?.address || '127.0.0.1'; }
function lanAddresses() { return [...new Set(lanInterfaces().map(x => x.address))]; }

module.exports = { srv, PORT, lan, remotePrintEmitter, ghCommand, syncGithub, githubSyncStatus };
scheduleGithubSync();
if (require.main === module) srv.listen(PORT, '127.0.0.1', () => console.log('POS: http://' + lan() + ':' + PORT));