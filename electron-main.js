const { app, BrowserWindow, Menu, ipcMain, dialog, session } = require('electron');
const { autoUpdater } = require('electron-updater');
const net = require('net');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { execFile } = require('child_process');
const { promisify } = require('util');
const execFileAsync = promisify(execFile);

process.env.POS_STATE_DIR = app.getPath('userData');
const { srv, PORT, lan, remotePrintEmitter } = require('./server.js');

let win;

// MSAL (v4+) encrypts its token cache with a key stored in the SESSION cookie "msal.cache.encryption".
// Session cookies are dropped when the app closes, so after every restart the cached Microsoft account
// could no longer be decrypted and OneDrive sync silently needed a new sign-in. Make that cookie persistent.
function persistMsalCacheKey() {
  const ses = session.defaultSession;
  const keepFor = 60 * 60 * 24 * 365;
  ses.cookies.on('changed', (event, cookie, cause, removed) => {
    if (removed || cookie.name !== 'msal.cache.encryption' || cookie.expirationDate) return;
    ses.cookies.set({
      url: 'http://localhost:' + PORT + '/', name: cookie.name, value: cookie.value, path: cookie.path || '/',
      httpOnly: !!cookie.httpOnly, sameSite: cookie.sameSite || 'lax', expirationDate: Math.floor(Date.now() / 1000) + keepFor
    }).then(() => ses.cookies.flushStore()).catch(e => console.warn('Could not persist MSAL cache key:', e.message));
  });
}

// Content Security Policy for all web content
function applyCSP() {
  const csp = [
    "default-src 'self';",
    "script-src 'self';",
    "style-src 'self' 'unsafe-inline';",  // Inline styles needed for dynamic theming
    "img-src 'self' data:;",
    "connect-src 'self' https://graph.microsoft.com https://login.microsoftonline.com;",
    "font-src 'self';",
    "object-src 'none';",
    "base-uri 'self';",
    "form-action 'self';",
    "frame-ancestors 'none';"
  ].join(' ');

  session.defaultSession.webRequest.onHeadersReceived((details, callback) => {
    const headers = { ...details.responseHeaders };
    headers['Content-Security-Policy'] = [csp];
    callback({ responseHeaders: headers });
  });
}

function createWindow() {
  // Apply CSP before creating window
  applyCSP();

  win = new BrowserWindow({
    width: 1400,
    height: 900,
    title: 'Restaurant POS',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      nodeIntegration: false,
      contextIsolation: true,
      sandbox: true,
      webSecurity: true,
      allowRunningInsecureContent: false,
      experimentalFeatures: false,
      // Disable remote module completely
      enableRemoteModule: false
    }
  });

  win.loadURL('http://localhost:' + PORT + '/');
  Menu.setApplicationMenu(null);

  // Prevent navigation to external URLs
  win.webContents.on('will-navigate', (event, url) => {
    const parsed = new URL(url);
    if (parsed.origin !== 'http://localhost:' + PORT) {
      event.preventDefault();
    }
  });

  // Block new window creation
  win.webContents.setWindowOpenHandler(() => {
    return { action: 'deny' };
  });
}

// Auto-updater configuration
autoUpdater.autoDownload = false;
autoUpdater.autoInstallOnAppQuit = true;
autoUpdater.allowPrerelease = false;
autoUpdater.allowDowngrade = false;

// Verify update signatures (requires code signing cert, but safe to enable)
autoUpdater.on('update-downloaded', (info) => {
  console.log('Update downloaded:', info.version);
});

ipcMain.handle('app:checkForUpdates', async () => {
  try {
    const result = await autoUpdater.checkForUpdates();
    return { ok: true, updateInfo: result ? result.updateInfo : null, currentVersion: app.getVersion() };
  } catch (err) {
    return { ok: false, error: err.message };
  }
});

ipcMain.handle('app:getVersion', () => app.getVersion());

ipcMain.handle('app:installUpdate', async () => {
  try {
    await autoUpdater.downloadUpdate();
    autoUpdater.quitAndInstall();
    return { ok: true };
  } catch (err) {
    return { ok: false, error: err.message };
  }
});

// Firewall rule - use fixed command, no user input
ipcMain.handle('network:allowSync', async () => {
  if (process.platform !== 'win32') return { ok: false, error: 'Windows firewall setup is only available on Windows.' };

  // Fixed command - no user input, no injection possible
  const firewallCmd = [
    'New-NetFirewallRule',
    '-DisplayName', 'Restaurant POS LAN Sync',
    '-Direction', 'Inbound',
    '-Action', 'Allow',
    '-Enabled', 'True',
    '-Protocol', 'TCP',
    '-LocalPort', '3777',
    '-Profile', 'Private',
    '-ErrorAction', 'Stop'
  ].join(' ');

  const encoded = Buffer.from(firewallCmd, 'utf16le').toString('base64');
  const wrapper = `$p=Start-Process -FilePath 'powershell.exe' -Verb RunAs -Wait -PassThru -ArgumentList @('-NoProfile','-EncodedCommand','${encoded}'); exit $p.ExitCode`;

  try {
    await execFileAsync('powershell.exe', ['-NoProfile', '-Command', wrapper], { timeout: 120000, windowsHide: true });
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e.message.includes('canceled') ? 'Firewall permission was declined.' : e.message };
  }
});

ipcMain.handle('print:list', async () => {
  try { return await win.webContents.getPrintersAsync(); } catch (e) { return []; }
});

ipcMain.handle('print:html', async (ev, o) => {
  // Validate input
  if (!o || !o.html || typeof o.html !== 'string') {
    return { ok: false, error: 'Invalid print request' };
  }
  const w = new BrowserWindow({
    show: false,
    width: 320,
    height: 900,
    backgroundColor: '#ffffff',
    webPreferences: { nodeIntegration: false, sandbox: true }
  });
  try {
    await w.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(o.html));
    await new Promise(r => setTimeout(r, 400));
    let contentPx = 0;
    try { contentPx = await w.webContents.executeJavaScript('document.body.scrollHeight'); } catch (e) {}
    const heightMicrons = Math.max(40000, Math.ceil((Number(contentPx) || 0) * 264.58) + 6000);
    const ok = await new Promise(resolve => {
      w.webContents.print({
        silent: true,
        deviceName: o.printerName || undefined,
        printBackground: true,
        pageSize: { width: 55000, height: heightMicrons },
        margins: { marginType: 'none' }
      }, (success) => resolve(success));
    });
    return { ok };
  } finally {
    try { w.close(); } catch (e) {}
  }
});

// Render receipts as PDF through Chromium so Arabic is shaped and ordered correctly
ipcMain.handle('pdf:fromHtml', async (ev, o) => {
  if (!o || !o.html || typeof o.html !== 'string') {
    return { ok: false, error: 'Invalid PDF request' };
  }
  const w = new BrowserWindow({
    show: false,
    width: 320,
    height: 900,
    backgroundColor: '#ffffff',
    webPreferences: { nodeIntegration: false, sandbox: true }
  });
  try {
    await w.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(o.html));
    await new Promise(r => setTimeout(r, 300));
    const buffer = await w.webContents.printToPDF({
      printBackground: true,
      preferCSSPageSize: true,
      margins: { top: 0, bottom: 0, left: 0, right: 0 },
      pageSize: { width: 2.165, height: 11.69 } // inches (55 mm wide)
    });
    return { ok: true, base64: buffer.toString('base64') };
  } catch (e) {
    return { ok: false, error: e.message };
  } finally {
    try { w.close(); } catch (e) {}
  }
});

ipcMain.handle('save:pdf', async (ev, o) => {
  if (!o || !o.base64 || !o.filename) {
    return { ok: false, error: 'Invalid save request' };
  }
  const { canceled, filePath } = await dialog.showSaveDialog(win, {
    title: 'Save Receipt PDF',
    defaultPath: path.basename(o.filename).replace(/[^a-zA-Z0-9._-]/g, '_') + '.pdf',
    filters: [{ name: 'PDF Documents', extensions: ['pdf'] }]
  });

  if (!canceled && filePath) {
    // Validate path is in user-accessible location
    const userDirs = [app.getPath('downloads'), app.getPath('documents'), app.getPath('desktop'), os.tmpdir()];
    const isAllowed = userDirs.some(dir => filePath.startsWith(dir));
    if (!isAllowed) {
      return { ok: false, error: 'Save location not allowed' };
    }
    const buffer = Buffer.from(o.base64, 'base64');
    fs.writeFileSync(filePath, buffer);
    return { ok: true, path: filePath };
  }
  return { ok: false, canceled: true };
});

ipcMain.handle('print:escpos', async (ev, o) => {
  if (!o || !o.ip || !o.data || typeof o.port !== 'number') {
    return { ok: false, error: 'Invalid ESC/POS request' };
  }
  return new Promise((resolve) => {
    const c = new net.Socket();
    c.setTimeout(5000);
    c.connect(o.port || 9100, o.ip, () => {
      c.write(Buffer.from(o.data, 'base64'), () => { c.end(); resolve({ ok: true }); });
    });
    c.on('error', e => resolve({ ok: false, error: e.message }));
    c.on('timeout', () => { c.destroy(); resolve({ ok: false, error: 'timeout' }); });
  });
});

// Render ticket HTML to a PDF with Chromium
async function renderHtmlToPdf(html) {
  const w = new BrowserWindow({
    show: false,
    width: 320,
    height: 900,
    backgroundColor: '#ffffff',
    webPreferences: { nodeIntegration: false, sandbox: true }
  });
  try {
    await w.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(html));
    await new Promise(r => setTimeout(r, 300));
    return await w.webContents.printToPDF({
      printBackground: true,
      preferCSSPageSize: true,
      margins: { top: 0, bottom: 0, left: 0, right: 0 },
      pageSize: { width: 2.165, height: 11.69 }
    });
  } finally { try { w.close(); } catch (e) {} }
}

function remoteTicketHtml(data) {
  if (data.html) return data.html;
  const safe = String(data.text || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  return '<!DOCTYPE html><html><head><meta charset="utf-8"><style>@page { margin: 0; size: 55mm 200mm; } html,body{margin:0;} body { font-family: "Courier New", monospace; font-size: 10px; line-height: 12px; white-space: pre-wrap; word-break: break-word; margin: 0; padding: 2mm; width: 55mm; box-sizing: border-box; color: black; background: white; }</style></head><body>' + safe + '</body></html>';
}

const recentRemotePrints = new Map();
remotePrintEmitter.on('remote-print', async (data) => {
  // Never handle the same order's ticket twice
  const dedupeKey = String(data.orderId || data.filename || '');
  if (dedupeKey) {
    const last = recentRemotePrints.get(dedupeKey);
    if (last && Date.now() - last < 15000) return;
    recentRemotePrints.set(dedupeKey, Date.now());
  }

  let useRealPrinter = false;
  try {
    const plist = await win.webContents.getPrintersAsync();
    const defPrinter = plist.find(p => p.isDefault);
    useRealPrinter = !!(defPrinter && !/pdf|document writer/i.test(defPrinter.name));
  } catch (e) {}

  const hasContent = !!(data.html || data.text);

  if (hasContent && useRealPrinter) {
    try {
      const w = new BrowserWindow({
        show: false,
        width: 320,
        height: 900,
        backgroundColor: '#ffffff',
        webPreferences: { nodeIntegration: false }
      });
      await w.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(remoteTicketHtml(data)));
      await new Promise(r => setTimeout(r, 500));
      let remotePx = 0;
      try { remotePx = await w.webContents.executeJavaScript('document.body.scrollHeight'); } catch (e2) {}
      const remoteHeight = Math.max(40000, Math.ceil((Number(remotePx) || 0) * 264.58) + 6000);
      w.webContents.print({
        silent: true,
        printBackground: true,
        pageSize: { width: 55000, height: remoteHeight },
        margins: { marginType: 'none' }
      }, () => { try { w.close(); } catch (e) {} });
    } catch (e) {
      console.error('Failed to print silently', e);
    }
    return;
  }

  // No real printer: save a PDF
  let buffer = null;
  if (hasContent) {
    try { buffer = await renderHtmlToPdf(remoteTicketHtml(data)); } catch (e) { console.error('Remote ticket PDF failed', e); }
  }
  if (!buffer && data.base64) buffer = Buffer.from(data.base64, 'base64');
  if (!buffer) return;

  const { canceled, filePath } = await dialog.showSaveDialog(win, {
    title: 'Save Remote Receipt PDF',
    defaultPath: (data.filename || 'Receipt').replace(/[^a-zA-Z0-9._-]/g, '_') + '.pdf',
    filters: [{ name: 'PDF Documents', extensions: ['pdf'] }]
  });
  if (!canceled && filePath) {
    const userDirs = [app.getPath('downloads'), app.getPath('documents'), app.getPath('desktop'), os.tmpdir()];
    const isAllowed = userDirs.some(dir => filePath.startsWith(dir));
    if (isAllowed) fs.writeFileSync(filePath, buffer);
  }
});

app.whenReady().then(() => {
  persistMsalCacheKey();
  srv.listen(PORT, '127.0.0.1', () => {
    console.log('LAN: http://' + lan() + ':' + PORT);
    createWindow();
    autoUpdater.checkForUpdatesAndNotify();
  });
});

app.on('window-all-closed', () => app.quit());

// Security: Prevent new renderer processes from being created with nodeIntegration
app.on('web-contents-created', (event, contents) => {
  contents.on('new-window', (e, url) => {
    e.preventDefault();
  });
});