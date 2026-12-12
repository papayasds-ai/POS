/* Live OneDrive synchronization. MSAL owns the sign-in cache; the POS UI never handles tokens. */
(() => {
  const GRAPH = 'https://graph.microsoft.com/v1.0';
  const FILE_NAME = 'RestaurantPOS_LiveSync.json';
  let etag = '';
  let fileId = '';
  let active = false;
  let busy = false;
  let lastCloudState = null;
  let uploadTimer = null;
  let pollTimer = null;
  let client = null;
  let clientPromise = null;
  let interactivePromise = null;
  let account = null;
  let redirectAccessToken = '';
  let redirectAccessTokenExpiresAt = 0;
  let redirectHandled = false;
  let syncHealthy = false;
  let primaryPaired = true; // becomes false for this session if the PC rejects this device's pairing token

  const dlog = (...a) => { try { if (window.__POS_DEBUG || localStorage.getItem('pos_debug') === '1') console.log('[onedrive]', ...a); } catch (_) {} };
  // Any network/auth step that never answers becomes a visible error instead of an endless "Connecting…".
  function withTimeout(promise, ms, label) {
    let timer;
    const timeout = new Promise((_, reject) => { timer = setTimeout(() => reject(new Error(label + ' did not respond within ' + Math.round(ms / 1000) + 's')), ms); });
    return Promise.race([promise, timeout]).finally(() => clearTimeout(timer));
  }

  let statusGood = false;
  function who() { return (account && (account.username || account.name)) || 'your Microsoft account'; }
  function status(message, good = false) {
    dlog('status:', message);
    statusGood = !!good && !/Connecting|Reconnecting|Finish Microsoft/i.test(message);
    const el = document.getElementById('backup-status');
    if (!el) return;
    el.textContent = message;
    el.style.color = good ? 'var(--ok)' : 'var(--bad)';
  }

  function getClientId() { return String(window.POS_MICROSOFT_CLIENT_ID || '').trim(); }

  function isMobileApp() {
    return location.origin === 'http://localhost' || location.origin === 'https://localhost' || location.origin === 'capacitor://localhost' ||
      (!!window.Capacitor && typeof window.Capacitor.isNativePlatform === 'function' && window.Capacitor.isNativePlatform());
  }

  function isAndroidNative() {
    return !!window.Capacitor && typeof window.Capacitor.getPlatform === 'function' &&
      window.Capacitor.getPlatform() === 'android' &&
      typeof window.Capacitor.isNativePlatform === 'function' && window.Capacitor.isNativePlatform();
  }

  function shouldRedirectAuth() { return !!window.posDesktop || isMobileApp(); }

  function getClient() {
    if (clientPromise) return clientPromise;
    if (!getClientId()) throw new Error('OneDrive connection is not configured yet. The POS publisher must finish the one-time Microsoft app registration.');
    if (!window.msal || !window.msal.PublicClientApplication) throw new Error('Microsoft sign-in library did not load. Check the app files and restart.');
    clientPromise = (async () => {
      dlog('getClient: creating PublicClientApplication');
      client = new window.msal.PublicClientApplication({
        auth: { clientId: getClientId(), authority: 'https://login.microsoftonline.com/consumers', redirectUri: location.origin + '/' },
        cache: { cacheLocation: 'localStorage', storeAuthStateInCookie: false },
        system: { loggerOptions: { loggerCallback: (lvl, msg) => dlog('[msal]', String(msg).slice(0, 200)), piiLoggingEnabled: false, logLevel: 3 } }
      });
      await withTimeout(client.initialize(), 15000, 'Microsoft sign-in initialisation');
      dlog('getClient: initialized');
      const result = await withTimeout(client.handleRedirectPromise(), 15000, 'Microsoft sign-in redirect handling');
      dlog('getClient: redirect handled', !!result);
      redirectHandled = true;
      if (result && result.accessToken) {
        redirectAccessToken = result.accessToken;
        redirectAccessTokenExpiresAt = result.expiresOn ? result.expiresOn.getTime() : Date.now() + 50 * 60 * 1000;
      }
      if (result && result.account) { account = result.account; client.setActiveAccount(account); }
      account = account || client.getActiveAccount() || client.getAllAccounts()[0] || null;
      if (account) client.setActiveAccount(account);
      return client;
    })().catch(error => {
      client = null;
      clientPromise = null;
      throw error;
    });
    return clientPromise;
  }

  function runInteractive(action) {
    if (interactivePromise) return interactivePromise;
    const pending = Promise.resolve().then(action).catch(error => { throw authError(error); });
    interactivePromise = pending;
    pending.then(
      () => { if (interactivePromise === pending) interactivePromise = null; },
      () => { if (interactivePromise === pending) interactivePromise = null; }
    );
    return pending;
  }

  function authError(error) {
    if (error && (error.errorCode === 'block_nested_popups' || error.errorCode === 'interaction_in_progress')) {
      return new Error('A Microsoft sign-in window is already open. Finish or close it, then try Connect OneDrive again.');
    }
    return error;
  }

  async function acquireGraphToken(interactive) {
    // Android must use the system-browser/native MSAL SDK flow. MSAL Browser
    // popups inside a Capacitor WebView time out and cannot safely hand auth
    // back from the device browser.
    if (isAndroidNative()) {
      const nativeAuth = window.Capacitor.Plugins && window.Capacitor.Plugins.OneDriveAuth;
      if (!nativeAuth || typeof nativeAuth.acquireToken !== 'function') {
        throw new Error('Native Microsoft sign-in is missing. Rebuild and reinstall this Android app.');
      }
      try {
        const result = await nativeAuth.acquireToken({ scopes: ['Files.ReadWrite.AppFolder'], interactive: !!interactive });
        if (!result || !result.accessToken) throw new Error('Microsoft did not return an access token.');
        if (result.username) account = { username: result.username, name: result.name || result.username };
        return result.accessToken;
      } catch (error) {
        if (!interactive && /no account|no signed-in account|login required/i.test(String(error && error.message))) {
          throw new Error('OneDrive needs you to reconnect. Tap Connect OneDrive.');
        }
        throw error;
      }
    }
    dlog('acquireGraphToken: start interactive=' + !!interactive);
    const c = await getClient();
    if (!account) account = c.getActiveAccount() || c.getAllAccounts()[0] || null;
    dlog('acquireGraphToken: client ready, account=' + (account && account.username));
    if (redirectAccessToken && redirectAccessTokenExpiresAt > Date.now() + 30000) return redirectAccessToken;
    if (!account) {
      if (!interactive) throw new Error('Connect your Microsoft account to resume OneDrive sync.');
      const request = { scopes: ['Files.ReadWrite.AppFolder'], prompt: 'select_account' };
      if (shouldRedirectAuth()) { await runInteractive(() => c.loginRedirect(request)); return null; }
      const result = await runInteractive(() => c.loginPopup(request));
      account = result.account; c.setActiveAccount(account);
      return result.accessToken;
    }
    try {
      const silent = await withTimeout(c.acquireTokenSilent({ scopes: ['Files.ReadWrite.AppFolder'], account }), 20000, 'Silent Microsoft token refresh');
      dlog('acquireGraphToken: silent ok');
      return silent.accessToken;
    } catch (e) {
      if (/did not respond/.test(String(e && e.message))) { clientPromise = null; client = null; throw e; }
      if (!interactive) throw new Error('OneDrive needs you to reconnect. Click Connect OneDrive.');
      if (shouldRedirectAuth()) { await runInteractive(() => c.acquireTokenRedirect({ scopes: ['Files.ReadWrite.AppFolder'], account })); return null; }
      try {
        return (await runInteractive(() => c.acquireTokenPopup({ scopes: ['Files.ReadWrite.AppFolder'], account }))).accessToken;
      } catch (popupError) { throw authError(popupError); }
    }
  }

  async function graphRequest(url, options = {}, interactive = false) {
    const token = await acquireGraphToken(interactive);
    if (!token) return null;
    dlog('graph', options.method || 'GET', url.slice(0, 100));
    const response = await withTimeout(fetch(url, { ...options, headers: { ...(options.headers || {}), Authorization: 'Bearer ' + token } }), 30000, 'OneDrive request');
    if (!response.ok) {
      const detail = await response.text();
      throw new Error('OneDrive request failed (' + response.status + '): ' + detail.slice(0, 220));
    }
    return response;
  }

  async function findSyncFile() {
    const url = GRAPH + '/me/drive/special/approot/children?$select=id,name,eTag,lastModifiedDateTime';
    const response = await graphRequest(url);
    if (!response) return null;
    const data = await response.json();
    return (data.value || []).find(x => x.name === FILE_NAME) || null;
  }

  async function readSyncFile(id) {
    // Graph can omit the download URL annotation on a $select query.
    // Fall back to the authenticated /content endpoint when it is absent.
    const itemUrl = GRAPH + '/me/drive/items/' + encodeURIComponent(id);
    const metadata = await graphRequest(itemUrl);
    const meta = await metadata.json();
    let response;
    if (meta['@microsoft.graph.downloadUrl']) {
      response = await fetch(meta['@microsoft.graph.downloadUrl']);
    } else {
      response = await graphRequest(itemUrl + '/content');
    }
    if (!response.ok) throw new Error('Could not download POS data from OneDrive (' + response.status + ').');
    return { content: await response.text(), eTag: meta.eTag || '' };
  }

  // Key-order-insensitive comparison: two devices can build identical data with different key order.
  function canon(v) {
    if (Array.isArray(v)) return '[' + v.map(canon).join(',') + ']';
    if (v && typeof v === 'object') return '{' + Object.keys(v).filter(k => v[k] !== undefined).sort().map(k => JSON.stringify(k) + ':' + canon(v[k])).join(',') + '}';
    return JSON.stringify(v === undefined ? null : v);
  }
  function same(a, b) { return canon(a) === canon(b); }
  const clone = v => JSON.parse(JSON.stringify(v));
  const isIdItem = x => x && typeof x === 'object' && !Array.isArray(x) && x.id != null;
  const isPrim = x => x === null || typeof x !== 'object';
  // Per-device cart drafts are not business data: they stay out of the cloud file (they made every cart tap re-upload everything).
  function syncable(s) {
    if (!s || typeof s !== 'object' || !('drafts' in s)) return s;
    const c = { ...s }; delete c.drafts; return c;
  }
  // The cloud version this device last saw is the common ancestor for the next 3-way merge. Keep it across restarts.
  const BASE_KEY = 'pos_onedrive_base';
  function persistBase() { try { if (lastCloudState) localStorage.setItem(BASE_KEY, JSON.stringify(lastCloudState)); else localStorage.removeItem(BASE_KEY); } catch (_) {} }
  function setCloudBase(s) { lastCloudState = s ? clone(syncable(s)) : null; persistBase(); }

  // base === undefined means "no known common ancestor" (first connection): lists are united instead of one side replacing the other,
  // and when the same value was set on both sides `pref` (the cloud copy) wins.
  function mergeState(base, local, remote, pref) {
    if (same(local, base)) return remote;
    if (same(remote, base)) return local;
    if (Array.isArray(local) && Array.isArray(remote) && (base === undefined || Array.isArray(base))) {
      const b0 = base || [];
      if ([...b0, ...local, ...remote].every(isIdItem)) {
        const bm = new Map(b0.map(x => [String(x.id), x])), lm = new Map(local.map(x => [String(x.id), x])), rm = new Map(remote.map(x => [String(x.id), x]));
        const merged = [];
        for (const id of new Set([...b0, ...local, ...remote].map(x => String(x.id)))) {
          const b = bm.get(id), l = lm.get(id), r = rm.get(id);
          if (l === undefined && r === undefined) continue;
          if (b === undefined) { merged.push(l === undefined ? r : r === undefined ? l : mergeState({}, l, r, pref)); continue; }
          if (l === undefined) { if (r !== undefined && !same(r, b)) merged.push(r); continue; }
          if (r === undefined) { if (!same(l, b)) merged.push(l); continue; }
          merged.push(mergeState(b, l, r, pref));
        }
        return merged;
      }
      if ([...b0, ...local, ...remote].every(isPrim)) {
        // Plain value lists (e.g. kitchen "prepped" ticks): 3-way set merge.
        const bk = new Set(b0.map(canon)), lk = new Set(local.map(canon));
        const removed = new Set([...bk].filter(k => !lk.has(k)));
        const out = remote.filter(x => !removed.has(canon(x)));
        const have = new Set(out.map(canon));
        for (const x of local) { const k = canon(x); if (!bk.has(k) && !have.has(k)) { out.push(x); have.add(k); } }
        return out;
      }
      return pref ? remote : local;
    }
    const isObj = x => x && typeof x === 'object' && !Array.isArray(x);
    if (isObj(local) && isObj(remote) && (base === undefined || isObj(base))) {
      const bs = base || {};
      const merged = {};
      for (const k of new Set([...Object.keys(bs), ...Object.keys(local), ...Object.keys(remote)])) {
        const value = mergeState(bs[k], local[k], remote[k], pref);
        if (value !== undefined) merged[k] = value;
      }
      return merged;
    }
    return pref ? remote : local;
  }
  function validateCloudState(value) {
    if (!value || value.format !== 'RestaurantPOS-OneDrive-Sync-v1' || !value.state || !Array.isArray(value.state.menu) || !Array.isArray(value.state.orders) || !value.state.settings) {
      throw new Error('The OneDrive POS sync file is invalid or from an incompatible app version.');
    }
    return value;
  }

  let dirty = false;

  async function reconcileFromCloud() {
    // Another device wrote first (HTTP 412): pull its version, 3-way merge with ours, then retry the upload.
    const meta = await findSyncFile();
    if (!meta) { etag = ''; return; }
    fileId = meta.id;
    const downloaded = await readSyncFile(fileId);
    const envelope = validateCloudState(JSON.parse(downloaded.content));
    await applyRemote(envelope.state);
    etag = downloaded.eTag || meta.eTag || '';
  }

  async function uploadCurrentState(force = false) {
    if (!active) return;
    if (busy && !force) { dirty = true; return; } // never drop an edit made while a poll/upload is running
    if (!force && lastCloudState && same(lastCloudState, syncable(state))) return; // nothing new: avoids ping-pong between devices
    const wasBusy = busy;
    busy = true;
    try {
      const url = GRAPH + '/me/drive/special/approot:/' + encodeURIComponent(FILE_NAME) + ':/content';
      for (let attempt = 0; attempt < 4; attempt++) {
        const envelope = { format: 'RestaurantPOS-OneDrive-Sync-v1', writer: deviceId, updatedAt: Date.now(), state: syncable(state) };
        const headers = { 'Content-Type': 'application/json' };
        if (etag) headers['If-Match'] = etag; // optimistic concurrency: refuse to overwrite another device's newer save
        let response;
        try {
          response = await graphRequest(url, { method: 'PUT', headers, body: JSON.stringify(envelope) });
        } catch (e) {
          if (/\((412|409)\)/.test(String(e && e.message))) { await reconcileFromCloud(); continue; }
          throw e;
        }
        if (!response) return;
        const meta = await response.json();
        fileId = meta.id || fileId; etag = meta.eTag || '';
        setCloudBase(envelope.state);
        syncHealthy = true;
        status('OneDrive sync is active for ' + (account && (account.username || account.name) || 'this Microsoft account') + '.', true);
        return;
      }
      throw new Error('another device kept saving at the same time; retrying shortly.');
    } finally {
      busy = wasBusy;
      if (!wasBusy && dirty) { dirty = false; scheduleUpload(); }
    }
  }

  function scheduleUpload() {
    if (!active) return;
    clearTimeout(uploadTimer);
    uploadTimer = setTimeout(() => uploadCurrentState().catch(e => {
      status('OneDrive sync paused: ' + e.message + ' Retrying…');
      clearTimeout(uploadTimer); uploadTimer = setTimeout(scheduleUpload, 15000); // keep trying instead of silently losing the edit
    }), 1800);
  }

  // Merge the cloud copy into this device. Returns true when the merged result still differs from the cloud copy (an upload is due).
  async function applyRemote(remoteState) {
    const remote = syncable(remoteState);
    // The ancestor is the cloud version this device last saw. Without one (first connection) lists are united, never replaced.
    let merged = syncable(mergeState(lastCloudState || undefined, syncable(state), remote, !lastCloudState));
    const localDrafts = state && state.drafts;
    if (localDrafts !== undefined) merged = { ...merged, drafts: localDrafts };
    const hasPrimary = primaryPaired && typeof API !== 'undefined' && API && typeof apiToken !== 'undefined' && apiToken;
    let savedByPrimary = false;
    if (hasPrimary) {
      const ancestor = (typeof syncedState !== 'undefined' && syncedState) || state;
      let result;
      try {
        result = await fetch(API + '/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-POS-Token': apiToken }, body: JSON.stringify({ state: merged, baseState: ancestor }) });
      } catch (netErr) {
        throw new Error('Could not reach the primary PC at ' + API + '. Check that the PC is on, the POS app is open, and this phone is on the same Wi-Fi.');
      }
      if (result.status === 401) {
        // Not paired with the PC (wrong/old token): OneDrive must keep working, so apply the cloud data on this device only.
        // The PC receives the same data through its own OneDrive sync. Re-pairing is optional and only re-enables the direct LAN link.
        primaryPaired = false;
        dlog('primary PC rejected the pairing token; continuing with OneDrive only');
      } else if (!result.ok) {
        let detail = '';
        try { const j = await result.json(); detail = (j && (j.error || j.message)) || ''; } catch (_) {}
        throw new Error('The primary PC refused the OneDrive changes (HTTP ' + result.status + (detail ? ': ' + detail : '') + ').');
      } else {
        const saved = await result.json();
        merged = saved.state || merged;
        savedByPrimary = true;
        if (typeof lastRev !== 'undefined' && saved.rev != null && Number.isFinite(Number(saved.rev))) lastRev = Math.max(lastRev, Number(saved.rev));
      }
    }
    if (typeof rememberSyncedState === 'function' && savedByPrimary) rememberSyncedState(merged);
    state = merged;
    try { localStorage.setItem('pos_state_cache', JSON.stringify(state)); } catch (_) {}
    setCloudBase(remote); // what the cloud holds right now; anything we have beyond it is still to be uploaded
    if (typeof render === 'function') render();
    return !same(syncable(merged), remote);
  }

  async function pollOneDrive() {
    if (!active || busy) return;
    busy = true;
    try {
      const meta = await findSyncFile();
      if (!meta) { await uploadCurrentState(true); return; }
      fileId = meta.id;
      if (!meta.eTag || meta.eTag === etag) {
        if (!syncHealthy || !statusGood) { syncHealthy = true; status('OneDrive sync is active for ' + (account && (account.username || account.name) || 'this Microsoft account') + '.', true); }
        return;
      }
      const downloaded = await readSyncFile(fileId);
      if (downloaded.eTag === etag) return;
      const envelope = validateCloudState(JSON.parse(downloaded.content));
      if (envelope.writer === deviceId) {
        // Our own earlier upload (e.g. from before a restart). Local edits made since then are still to be sent.
        etag = downloaded.eTag || meta.eTag;
        setCloudBase(envelope.state);
        syncHealthy = true;
        if (!same(lastCloudState, syncable(state))) dirty = true;
        return;
      }
      const needsUpload = await applyRemote(envelope.state);
      // Remember the version only AFTER it was applied, so a failed apply (e.g. PC unreachable) is retried on the next poll.
      etag = downloaded.eTag || meta.eTag;
      if (needsUpload) await uploadCurrentState(true);
      else status('Synced changes from OneDrive.', true);
      syncHealthy = true;
    } catch (e) { syncHealthy = false; status('OneDrive sync paused: ' + e.message, false); }
    finally { busy = false; if (dirty) { dirty = false; scheduleUpload(); } }
  }
  function startSync() {
    active = true; localStorage.setItem('pos_onedrive_sync_active', '1');
    clearInterval(pollTimer); pollTimer = setInterval(pollOneDrive, 5000);
    pollOneDrive();
  }

  async function installMobileAuthReturn() {
    // Native MSAL owns the Android browser callback through the `msauth://`
    // redirect URI and Android intent filter. Do not hijack it as a localhost URL.
    if (isAndroidNative()) return false;
    if (!isMobileApp()) return false;
    const appPlugin = window.Capacitor.Plugins && window.Capacitor.Plugins.App;
    if (!appPlugin || typeof appPlugin.addListener !== 'function') {
      status('Phone sign-in return support is missing. Rebuild and install the latest POS app.', false);
      return false;
    }
    const pendingKey = 'pos_onedrive_callback_pending';
    const handoff = url => {
      try {
        const callback = new URL(url || '');
        if (callback.protocol !== 'http:' || callback.hostname !== 'localhost') return false;
        if (!callback.searchParams.has('code') && !callback.searchParams.has('error')) return false;
        if (location.href === callback.href) { localStorage.removeItem(pendingKey); localStorage.removeItem(pendingKey + '_at'); return false; }
        localStorage.setItem('pos_onedrive_sync_active', '1');
        localStorage.removeItem('pos_onedrive_sync_disabled');
        localStorage.setItem(pendingKey, callback.href);
        localStorage.setItem(pendingKey + '_at', String(Date.now()));
        window.location.replace(callback.href);
        return true;
      } catch (_) { return false; }
    };
    await appPlugin.addListener('appUrlOpen', event => handoff(event && event.url));
    const pending = localStorage.getItem(pendingKey);
    if (pending) {
      if (location.href === pending) { localStorage.removeItem(pendingKey); localStorage.removeItem(pendingKey + '_at'); return false; }
      const pendingAt = Number(localStorage.getItem(pendingKey + '_at') || 0);
      if (pendingAt && Date.now() - pendingAt < 90000) return true;
      localStorage.removeItem(pendingKey);
      localStorage.removeItem(pendingKey + '_at');
    }
    const launch = await appPlugin.getLaunchUrl();
    return handoff(launch && launch.url);
  }

  window.connectOneDrive = async function() {
    const button = document.getElementById('onedrive-connect-btn');
    if (active && syncHealthy && pollTimer) {
      status('Already connected to OneDrive (' + who() + '). Sync is running.', true);
      pollOneDrive();
      return;
    }
    if (button) button.disabled = true;
    status('Connecting to your Microsoft account…', true);
    try {
      if (!isAndroidNative()) await getClient();
      // Persist intent before starting a mobile redirect. loginRedirect leaves
      // this document immediately, so writing the marker after it returns loses it.
      localStorage.removeItem('pos_onedrive_sync_disabled');
      active = true;
      localStorage.setItem('pos_onedrive_sync_active', '1');
      const token = await acquireGraphToken(true);
      if (!token) {
        status('Finish Microsoft sign-in in the browser. Sync will start when you return to the app.', true);
        return;
      }
      status('Connected to ' + who() + '. Syncing your data…', true);
      const meta = await findSyncFile();
      if (meta) {
        fileId = meta.id;
        const downloaded = await readSyncFile(fileId);
        const envelope = validateCloudState(JSON.parse(downloaded.content));
        etag = downloaded.eTag || meta.eTag || '';
        const needsUpload = await applyRemote(envelope.state);
        active = true;
        if (needsUpload) await uploadCurrentState(true); // push what only this device had
      } else {
        setCloudBase(null);
        active = true;
        await uploadCurrentState(true);
      }
      syncHealthy = true;
      startSync();
      status('Connected to OneDrive as ' + who() + '. Sync is active.', true);
    } catch (e) { syncHealthy = false; status(e.message, false); }
    finally { if (button) button.disabled = false; }
  };

  window.backupNow = async function() {
    try {
      if (!active) { await window.connectOneDrive(); return; }
      await pollOneDrive();   // pull first, then push whatever is still local-only
      await uploadCurrentState();
      if (syncHealthy) status('Synced with OneDrive.', true);
    } catch (e) { status('OneDrive backup failed: ' + e.message); }
  };

  window.restoreBackup = async function() {
    try {
      const token = await acquireGraphToken(true);
      if (!token) return;
      const meta = await findSyncFile();
      if (!meta) throw new Error('No Restaurant POS backup exists in this Microsoft account yet.');
      fileId = meta.id;
      const downloaded = await readSyncFile(fileId);
      const envelope = validateCloudState(JSON.parse(downloaded.content));
      if (typeof confirm === 'function' && !confirm('Merge the latest OneDrive data into this POS?')) return;
      etag = downloaded.eTag || meta.eTag || '';
      const needsUpload = await applyRemote(envelope.state);
      startSync();
      if (needsUpload) await uploadCurrentState(true);
      status('Latest OneDrive data restored and sync is active.', true);
    } catch (e) { status('OneDrive restore failed: ' + e.message, false); }
  };

  window.disconnectOneDrive = function() {
    active = false; localStorage.removeItem('pos_onedrive_sync_active');
    localStorage.setItem('pos_onedrive_sync_disabled', '1');
    clearInterval(pollTimer); clearTimeout(uploadTimer); pollTimer = null;
    syncHealthy = false; setCloudBase(null); etag = ''; // another Microsoft account must not be merged against this account's history
    if (client) client.setActiveAccount(null);
    if (isAndroidNative()) {
      const nativeAuth = window.Capacitor.Plugins && window.Capacitor.Plugins.OneDriveAuth;
      if (nativeAuth && typeof nativeAuth.signOut === 'function') nativeAuth.signOut().catch(() => {});
    }
    account = null; status('OneDrive sync disconnected on this device.', true);
  };

  async function initialize() {
    try {
      if (await installMobileAuthReturn()) return;
      if (!getClientId()) { status('OneDrive will be ready after the POS publisher completes its one-time Microsoft app registration.', false); return; }
      if (!isAndroidNative()) await getClient();
      if (account && localStorage.getItem('pos_onedrive_sync_disabled') !== '1') {
        status('Reconnecting OneDrive sync…', true);
        startSync();
      } else if (account) status('Microsoft account is connected. Press Connect OneDrive to start syncing on this device.', true);
      else status('Connect OneDrive to sync this device through your Microsoft account.', false);
    } catch (e) { status('OneDrive setup error: ' + e.message, false); }
  }

  try { const savedBase = localStorage.getItem(BASE_KEY); if (savedBase) lastCloudState = JSON.parse(savedBase); } catch (_) { lastCloudState = null; }
  const pollSoon = () => { if (active) pollOneDrive(); };
  window.addEventListener('online', pollSoon);
  document.addEventListener('visibilitychange', () => { if (!document.hidden) pollSoon(); });
  window.addEventListener('pos-state-saved', scheduleUpload);
  window.addEventListener('load', initialize, { once: true });
})();
