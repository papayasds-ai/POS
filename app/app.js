/* app.js — Standalone, error-catching, full POS */
const I18N = {
  en: {
    app_name:"Restaurant POS",pos:"Point of Sale",kds:"Kitchen Display",completed:"Completed",
    admin:"Admin",printers:"Printers",info:"Info",order_type:"Order Type",dine_in:"Dine-In",
    takeout:"Takeout",waiter:"Waiter",select_table:"Select Table",menu:"Menu",
    current_order:"Current Order",subtotal:"Subtotal",tax:"Tax",total:"Total",
    send_to_kitchen:"Send to Kitchen",clear:"Clear",print_receipt:"Print Receipt",
    preview:"Preview",mark_paid:"Paid & Print",reprint:"Reprint",recall:"Recall",
    bump:"Order Ready",no_items:"Select a table and tap items",
    select_table_first:"Select a table first",cart_empty:"Cart is empty",
    pick_waiter:"Pick a waiter",tables:"Tables",menu_items:"Menu Items",waiters:"Waiters",
    add:"Add",remove:"Remove",name:"Name",price:"Price",category:"Category",pin:"PIN",
    settings:"Settings",restaurant_name:"Restaurant Name",wifi_name:"Wi-Fi Name",
    wifi_password:"Wi-Fi Password",tax_rate:"Tax Rate (%)",save_settings:"Save Settings",
    saved:"Saved",connected_to:"Connected to",danger_zone:"Danger Zone",wipe_data:"Remove All Data",wipe_desc:"Permanently deletes all orders, tables, menu items and waiters on every connected device. Settings are kept.",wipe_confirm1:"Delete ALL orders, tables, menu items and waiters? This cannot be undone.",wipe_confirm2:"Last warning: this erases the data on every connected device. Continue?",wipe_done:"All data was removed.",forget_pc:"Forget PC",
    configure_printers:"Select System Printer",select_printer:"Select Printer",
    how_printing_works:"How printing works",
    printing_desc:"The app uses the standard Windows or Android print dialog. Any printer installed on your system will appear in the dropdown.",
    how_sync_works:"How sync works",
    sync_desc:"The primary Windows PC hosts the data. Devices sync automatically when they can reach it on the same router. Routed networks may need the PC address and pairing token entered manually.",
    current_server:"Current server",
    sync_help:"If the phone can't find the PC, tap Forget PC in Admin, then reopen the app.",
    print_preview:"Print Preview",close:"Close",print:"Print",no_printer:"No printer configured. Go to Printers tab.",
    only_windows:"Only available in the Windows app",
    no_os_printers:"No OS printers found",system_printers:"System printers",
    active:"Active",paid:"Paid",language:"Language",english:"English",french:"Français",arabic:"العربية",
    payment_confirmed:"Payment Confirmed",thank_you:"Thank you!",
    searching_pc:"Searching for PC...",no_pc_found:"No PC found",live:"Live",
    pair_required:"PC found — pairing required",
    offline:"Offline",reconnecting:"Reconnecting...",connecting:"Connecting...",
    dark:"Dark",light:"Light",no_active_orders:"No active orders. Send one from POS.",
    no_completed_orders:"No completed orders yet.",auto_print_on_paid:"Auto-print receipt when paid",
    remove_confirm:"Remove this item?",test_item:"Test Item",preview_order:"Preview",
    order:"Order",table:"Table",type:"Type",time:"Time",order_hash:"Order #{n}",
    items_count:"items",qty:"Qty",notes:"Notes",kitchen_ticket:"Kitchen Ticket",
    print_kitchen:"Print Kitchen Ticket",auto_print_kitchen:"Auto-print kitchen on send",
    language_restart:"Language applied",payment_question:"Mark this order as paid and print receipt?"
  },
  fr: {
    app_name:"Restaurant POS",pos:"Point de Vente",kds:"Écran Cuisine",completed:"Terminés",
    admin:"Admin",printers:"Imprimantes",info:"Info",order_type:"Type de Commande",
    dine_in:"Sur Place",takeout:"À Emporter",waiter:"Serveur",select_table:"Sélectionner une Table",
    menu:"Menu",current_order:"Commande Actuelle",subtotal:"Sous-total",tax:"TVA",total:"Total",
    send_to_kitchen:"Envoyer en Cuisine",clear:"Effacer",print_receipt:"Imprimer le Reçu",
    preview:"Aperçu",mark_paid:"Payé & Imprimer",reprint:"Réimprimer",recall:"Rappeler",
    bump:"Commande Prête",no_items:"Sélectionnez une table et des articles",
    select_table_first:"Sélectionnez d'abord une table",cart_empty:"Panier vide",
    pick_waiter:"Choisissez un serveur",tables:"Tables",menu_items:"Articles du Menu",
    waiters:"Serveurs",add:"Ajouter",remove:"Supprimer",name:"Nom",price:"Prix",
    category:"Catégorie",pin:"Code PIN",settings:"Paramètres",
    restaurant_name:"Nom du Restaurant",wifi_name:"Nom du Wi-Fi",
    wifi_password:"Mot de Passe Wi-Fi",tax_rate:"Taux de TVA (%)",
    save_settings:"Enregistrer",saved:"Enregistré",connected_to:"Connecté à",
    danger_zone:"Zone dangereuse",wipe_data:"Supprimer toutes les données",wipe_desc:"Supprime définitivement toutes les commandes, tables, articles du menu et serveurs sur tous les appareils connectés. Les paramètres sont conservés.",wipe_confirm1:"Supprimer TOUTES les commandes, tables, articles et serveurs ? Cette action est irréversible.",wipe_confirm2:"Dernier avertissement : les données seront effacées sur tous les appareils connectés. Continuer ?",wipe_done:"Toutes les données ont été supprimées.",forget_pc:"Oublier le PC",configure_printers:"Sélectionner l'Imprimante Système",
    select_printer:"Sélectionner l'Imprimante",
    how_printing_works:"Comment fonctionne l'impression",
    printing_desc:"L'application utilise la boîte de dialogue d'impression standard. Toute imprimante installée apparaîtra dans la liste.",
    how_sync_works:"Comment fonctionne la synchronisation",
    sync_desc:"Le PC Windows principal héberge les données. Les appareils se synchronisent lorsqu'ils peuvent le joindre sur le même routeur. Les réseaux routés peuvent nécessiter l'adresse du PC et le code d'association.",
    current_server:"Serveur actuel",
    sync_help:"Si le téléphone ne trouve pas le PC, appuyez sur Oublier le PC.",
    print_preview:"Aperçu d'Impression",close:"Fermer",print:"Imprimer",
    no_printer:"Aucune imprimante configurée. Allez dans l'onglet Imprimantes.",
    only_windows:"Disponible uniquement dans l'application Windows",
    no_os_printers:"Aucune imprimante système trouvée",system_printers:"Imprimantes système",
    active:"Actives",paid:"Payé",language:"Langue",english:"English",french:"Français",arabic:"العربية",
    payment_confirmed:"Paiement Confirmé",thank_you:"Merci !",
    searching_pc:"Recherche du PC...",no_pc_found:"Aucun PC trouvé",live:"En Direct",
    pair_required:"PC trouvé — association requise",
    offline:"Hors Ligne",reconnecting:"Reconnexion...",connecting:"Connexion...",
    dark:"Sombre",light:"Clair",no_active_orders:"Aucune commande active.",
    no_completed_orders:"Aucune commande terminée.",auto_print_on_paid:"Imprimer le reçu automatiquement au paiement",
    remove_confirm:"Supprimer cet élément ?",test_item:"Article Test",preview_order:"Aperçu",
    order:"Commande",table:"Table",type:"Type",time:"Heure",order_hash:"Commande #{n}",
    items_count:"articles",qty:"Qté",notes:"Notes",kitchen_ticket:"Ticket Cuisine",
    print_kitchen:"Imprimer le Ticket Cuisine",auto_print_kitchen:"Imprimer automatiquement en cuisine",
    language_restart:"Langue appliquée",payment_question:"Marquer cette commande comme payée et imprimer le reçu ?"
  },
  ar: {
    app_name:"نقطة البيع",pos:"نقطة البيع",kds:"شاشة المطبخ",completed:"المكتملة",
    admin:"الإدارة",printers:"الطابعات",info:"معلومات",order_type:"نوع الطلب",
    dine_in:"داخل المطعم",takeout:"للخارج",waiter:"النادل",select_table:"اختر طاولة",
    menu:"القائمة",current_order:"الطلب الحالي",subtotal:"المجموع الفرعي",tax:"الضريبة",
    total:"المجموع",send_to_kitchen:"أرسل إلى المطبخ",clear:"مسح",
    print_receipt:"طباعة الفاتورة",preview:"معاينة",mark_paid:"مدفوع وطباعة",
    reprint:"إعادة طباعة",recall:"استرجاع",bump:"الطلب جاهز",
    no_items:"اختر طاولة واضغط على العناصر",select_table_first:"اختر طاولة أولاً",
    cart_empty:"السلة فارغة",pick_waiter:"اختر نادلاً",tables:"الطاولات",
    menu_items:"عناصر القائمة",waiters:"النُدل",add:"إضافة",remove:"حذف",
    name:"الاسم",price:"السعر",category:"الفئة",pin:"رقم سري",settings:"الإعدادات",
    restaurant_name:"اسم المطعم",wifi_name:"اسم الواي فاي",
    wifi_password:"كلمة سر الواي فاي",tax_rate:"نسبة الضريبة (%)",
    save_settings:"حفظ الإعدادات",saved:"تم الحفظ",connected_to:"متصل بـ",
    danger_zone:"منطقة الخطر",wipe_data:"حذف جميع البيانات",wipe_desc:"يحذف نهائياً جميع الطلبات والطاولات وعناصر القائمة والنادلين على كل الأجهزة المتصلة. تبقى الإعدادات كما هي.",wipe_confirm1:"هل تريد حذف جميع الطلبات والطاولات وعناصر القائمة والنادلين؟ لا يمكن التراجع عن هذا الإجراء.",wipe_confirm2:"تحذير أخير: سيتم مسح البيانات من كل الأجهزة المتصلة. هل تريد المتابعة؟",wipe_done:"تم حذف جميع البيانات.",forget_pc:"نسيان الكمبيوتر",configure_printers:"اختر طابعة النظام",
    select_printer:"اختر الطابعة",
    how_printing_works:"كيف تعمل الطباعة",
    printing_desc:"يستخدم التطبيق نافذة الطباعة القياسية. ستظهر أي طابعة مثبتة في القائمة.",
    how_sync_works:"كيف تعمل المزامنة",
    sync_desc:"يستضيف كمبيوتر Windows الرئيسي البيانات. تتم المزامنة عندما تستطيع الأجهزة الوصول إليه عبر الموجّه نفسه. قد تتطلب الشبكات الموجّهة إدخال عنوان الكمبيوتر ورمز الاقتران يدويًا.",
    current_server:"الخادم الحالي",
    sync_help:"إذا لم يجد الهاتف الكمبيوتر، اضغط نسيان الكمبيوتر وأعد فتح التطبيق.",
    print_preview:"معاينة الطباعة",close:"إغلاق",print:"طباعة",
    no_printer:"لا توجد طابعة. اذهب إلى تبويب الطابعات.",
    only_windows:"متاح فقط في تطبيق Windows",
    no_os_printers:"لا توجد طابعات نظام",system_printers:"طابعات النظام",
    active:"النشطة",paid:"مدفوع",language:"اللغة",
    english:"English",french:"Français",arabic:"العربية",
    payment_confirmed:"تم الدفع",thank_you:"شكراً!",
    searching_pc:"يبحث عن الكمبيوتر...",no_pc_found:"لم يتم العثور",live:"مباشر",
    pair_required:"تم العثور على الكمبيوتر — يلزم الاقتران",
    offline:"غير متصل",reconnecting:"إعادة الاتصال...",connecting:"جارٍ الاتصال...",
    dark:"داكن",light:"فاتح",no_active_orders:"لا توجد طلبات نشطة.",
    no_completed_orders:"لا توجد طلبات مكتملة.",auto_print_on_paid:"طباعة الفاتورة تلقائياً عند الدفع",
    remove_confirm:"حذف هذا العنصر؟",test_item:"عنصر تجريبي",preview_order:"معاينة",
    order:"طلب",table:"طاولة",type:"نوع",time:"وقت",order_hash:"طلب #{n}",
    items_count:"عناصر",qty:"كمية",notes:"ملاحظات",kitchen_ticket:"تذكرة المطبخ",
    print_kitchen:"طباعة تذكرة المطبخ",auto_print_kitchen:"طباعة تلقائية عند الإرسال للمطبخ",
    language_restart:"تم تطبيق اللغة",payment_question:"هل تريد تعليم هذا الطلب كمدفوع وطباعة الفاتورة؟"
  }
};

window.t = function(key, params) {
  const lang = (window.APP_LANG || 'en');
  const dict = I18N[lang] || I18N.en;
  let s = dict[key] || I18N.en[key] || key;
  if (params) for (const k in params) s = s.split('{' + k + '}').join(params[k]);
  return s;
};

window.onerror = function(msg, url, line) {
  let banner = document.getElementById('error-banner');
  if (!banner) {
    banner = document.createElement('div');
    banner.id = 'error-banner';
    banner.style.cssText = 'position:fixed;top:0;left:0;right:0;background:#ef4444;color:#fff;padding:16px;z-index:9999;font-family:monospace;font-size:14px;font-weight:bold;text-align:center;';
    document.body.prepend(banner);
  }
  banner.textContent = 'JS Error: ' + msg + ' (line ' + line + ')';
};

let state = { tables: [], menu: [], waiters: [], orders: [], settings: { language: 'en', autoPrint: true, autoPrintKitchen: false, printerName: '', githubRepo: 'papayasds-ai/POS' }, printers: [] };
let syncedState = null;
let saveQueue = Promise.resolve();
let apiToken = localStorage.getItem('pos_server_token') || 'open'; // pairing token is no longer required by the PC
let eventStreamController = null;
let offlineChanges = (() => { try { return JSON.parse(localStorage.getItem('pos_offline_changes') || 'null'); } catch (_) { return null; } })();
// localVersion counts local edits; pendingSaves counts POSTs not yet answered; sseMissed marks a server broadcast we skipped while saving.
let localVersion = 0, pendingSaves = 0, sseMissed = false, sseConn = null, flushTimer = null, reconnectTimer = null, reconnectFailures = 0, settingsDirty = false, loadingState = false;
// Unsent edits survive an app restart: they are kept (with the server copy they were based on) until the primary PC accepts them.
function setOffline(value) {
  offlineChanges = value;
  try {
    if (value && (apiToken || localStorage.getItem('pos_server_token'))) localStorage.setItem('pos_offline_changes', JSON.stringify(value));
    else localStorage.removeItem('pos_offline_changes');
  } catch (_) {}
}
const cloneState = value => JSON.parse(JSON.stringify(value));
function rememberSyncedState(value) { syncedState = cloneState(value); try { localStorage.setItem('pos_state_synced_cache', JSON.stringify(syncedState)); } catch (_) {} }
let current = { tableId: null, type: 'dine-in', waiter: null, items: [] };
const deviceId = localStorage.getItem('pos_device_id') || (() => { const id = (crypto.randomUUID ? crypto.randomUUID() : 'device-' + Date.now() + '-' + Math.random().toString(36).slice(2)); localStorage.setItem('pos_device_id', id); return id; })();
let activeCat = 'All';
const ipcRenderer = window.posDesktop || null;

// The unsent cart belongs to this device only, so it is kept locally. Writing it into the shared state made every
// tap on every device re-save, re-broadcast and re-upload the whole POS database.
function persistDraft() {
  try { localStorage.setItem('pos_draft_' + deviceId, JSON.stringify({ tableId: current.tableId, type: current.type, waiterId: current.waiter && current.waiter.id, items: current.items })); } catch (_) {}
  return Promise.resolve();
}
function restoreDraft() {
  let draft = null;
  try { draft = JSON.parse(localStorage.getItem('pos_draft_' + deviceId) || 'null'); } catch (_) {}
  if (!draft) draft = state.drafts && state.drafts[deviceId]; // drafts saved by older versions lived in the shared state
  if (!draft) return;
  current.tableId = draft.tableId || null; current.type = draft.type || 'dine-in';
  current.waiter = state.waiters.find(w => w.id === draft.waiterId) || state.waiters[0] || null;
  current.items = Array.isArray(draft.items) ? draft.items : [];
}

const isNative =
  (!!window.Capacitor && typeof window.Capacitor.isNativePlatform === 'function' && window.Capacitor.isNativePlatform()) ||
  location.origin === 'capacitor://localhost' ||
  location.origin === 'https://localhost' ||
  location.origin === 'http://localhost';

let API = isNative ? (localStorage.getItem('pos_server_url') || '') : location.origin;
if (!API && !isNative) API = 'http://127.0.0.1:3777';

const $ = id => document.getElementById(id);
const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

function setConn(key, ok) {
  const el = $('conn'); if (!el) return;
  el.textContent = window.t(key);
  el.classList.toggle('ok', !!ok);
}

function applyLanguage(lang) {
  window.APP_LANG = lang;
  localStorage.setItem('pos_lang', lang);
  
  document.documentElement.lang = lang;
  document.documentElement.dir = 'ltr';
  document.body.classList.remove('rtl');
  
  document.querySelectorAll('[data-i18n]').forEach(el => {
    el.textContent = window.t(el.dataset.i18n);
  });
  document.querySelectorAll('[data-i18n-placeholder]').forEach(el => {
    el.placeholder = window.t(el.dataset.i18nPlaceholder);
  });
  if ($('hdr-name')) $('hdr-name').textContent = state.settings.restaurantName || window.t('app_name');
  if ($('theme-btn')) {
    const span = $('theme-btn').querySelector('span');
    if (span) span.textContent = window.t(state.settings.theme === 'dark' ? 'light' : 'dark');
  }
  if ($('lang-select')) $('lang-select').value = lang;
  render();
}

async function getLocalIPs() {
  return new Promise(resolve => {
    const ips = new Set(); let pc;
    try { pc = new RTCPeerConnection({ iceServers: [] }); } catch (e) { resolve([]); return; }
    pc.createDataChannel('');
    pc.onicecandidate = e => {
      if (!e.candidate) { try{pc.close();}catch(_){}; resolve([...ips]); return; }
      const m = e.candidate.candidate.match(/(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})/);
      if (m && !m[1].startsWith('127.') && !m[1].startsWith('169.254.')) ips.add(m[1]);
    };
    pc.createOffer().then(o => pc.setLocalDescription(o)).catch(() => { try{pc.close();}catch(_){}; resolve([...ips]); });
    setTimeout(() => { try{pc.close();}catch(_){}; resolve([...ips]); }, 1500);
  });
}
async function probe(url) {
  try {
    const ctrl = new AbortController(); const t = setTimeout(() => ctrl.abort(), 400);
    const r = await fetch(url + '/api/info', { signal: ctrl.signal });
    clearTimeout(t); return r.ok ? url : null;
  } catch { return null; }
}
async function scanSubnet(sub) {
  const order = [];
  for (let i = 100; i <= 200; i++) order.push(i);
  for (let i = 2; i <= 30; i++) order.push(i);
  for (let i = 1; i < 100; i++) order.push(i);
  for (let i = 201; i <= 254; i++) order.push(i);
  for (let i = 0; i < order.length; i += 25) {
    const batch = order.slice(i, i + 25).map(n => probe('http://' + sub + '.' + n + ':3777'));
    const hit = (await Promise.all(batch)).find(r => r);
    if (hit) return hit;
  }
  return null;
}
async function discoverServer() {
  setConn('searching_pc', false);
  const ips = await getLocalIPs();
  if (ips.length) {
    const subs = [...new Set(ips.map(ip => ip.split('.').slice(0, 3).join('.')))];
    for (const s of subs) { const hit = await scanSubnet(s); if (hit) return hit; }
  }
  const common = ['192.168.0', '192.168.1', '192.168.11', '192.168.100', '10.0.0', '10.0.1', '10.1.1'];
  for (const s of common) { const hit = await scanSubnet(s); if (hit) return hit; }
  return null;
}
async function ensureApi() {
  if (API) return true;
  if (!isNative) { API = location.origin; return true; }
  const found = await discoverServer();
  if (found) { API = found; localStorage.setItem('pos_server_url', found); return true; }
  
  if ($('manual-connect-box')) $('manual-connect-box').style.display = 'block';
  setConn('no_pc_found', false);
  return false;
}

let stateLoaded = false, lastRev = 0, pendingSse = null, rediscoverNext = false, sseLastBytes = 0;

function normalizeState() {
  if (!state.printers) state.printers = [];
  if (!state.settings) state.settings = {};
  if (!state.settings.language) state.settings.language = 'en';
}

// Make a copy of the primary PC's state the local truth. `rev` orders server snapshots so an older one never replaces a newer one.
function adoptServerState(serverState, announce = true, rev = null) {
  state = serverState; normalizeState(); stateLoaded = true;
  if (rev != null && Number.isFinite(rev)) lastRev = Math.max(lastRev, rev);
  rememberSyncedState(state);
  try { localStorage.setItem('pos_state_cache', JSON.stringify(state)); } catch (_) {}
  if (announce) { setConn('live', true); applyLanguage(state.settings.language); window.dispatchEvent(new Event('pos-state-saved')); }
}

function useCachedState() {
  if (stateLoaded) return;
  try {
    const cached = localStorage.getItem('pos_state_cache');
    if (!cached) return;
    state = JSON.parse(cached); normalizeState();
    syncedState = offlineChanges ? cloneState(offlineChanges.base) : (JSON.parse(localStorage.getItem('pos_state_synced_cache') || 'null') || cloneState(state));
    restoreDraft(); stateLoaded = true; applyLanguage(state.settings.language || 'en');
  } catch (_) {}
}

// A request that never answers (PC asleep, Wi-Fi dropped mid-request) must fail instead of blocking every later save and update.
function fetchTimeout(url, options = {}, ms = 20000) {
  const ctrl = new AbortController(); const timer = setTimeout(() => ctrl.abort(), ms);
  return fetch(url, { ...options, signal: ctrl.signal }).finally(() => clearTimeout(timer));
}

async function flushOffline() {
  if (!offlineChanges || !API || !apiToken) return null;
  try {
    const r = await fetchTimeout(API + '/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-POS-Token': apiToken }, body: JSON.stringify({ state: offlineChanges.state, baseState: offlineChanges.base }) });
    if (!r.ok) return null;
    const result = await r.json();
    if (!result || !result.state) return null;
    setOffline(null);
    return result;
  } catch (_) { return null; }
}

function scheduleFlushRetry() {
  clearTimeout(flushTimer);
  if (!offlineChanges) return;
  flushTimer = setTimeout(async () => {
    if (!offlineChanges) return;
    if (pendingSaves > 0 || !API || !apiToken) { scheduleFlushRetry(); return; }
    const v = localVersion;
    const result = await flushOffline();
    if (!result) { scheduleFlushRetry(); return; }
    if (v === localVersion && pendingSaves === 0) adoptServerState(result.state, true, result.rev);
  }, 5000);
}

function scheduleReconnect(slow) {
  clearTimeout(reconnectTimer);
  reconnectFailures++;
  // After a few failures the PC may simply have a new address (the router handed out another IP): look for it again.
  if (isNative && reconnectFailures % 3 === 0) rediscoverNext = true;
  reconnectTimer = setTimeout(() => { loadState(); }, slow ? 30000 : Math.min(20000, 2500 * reconnectFailures));
}

async function refetchServerState() {
  try {
    const r = await fetchTimeout(API + '/api/state', { headers: { 'X-POS-Token': apiToken } });
    if (!r.ok) return;
    adoptServerState(await r.json());
  } catch (_) {}
}

// Re-establish the live link right away when the device wakes up or the network comes back.
function nudgeConnection(force) {
  reconnectFailures = 0;
  if (sseConn) { if (force === true || Date.now() - sseLastBytes > 25000) sseConn.abort(); }
  else if (!loadingState) loadState();
  if (offlineChanges) scheduleFlushRetry();
}

async function loadState() {
  if (loadingState) return;
  loadingState = true;
  clearTimeout(reconnectTimer);
  try { await loadStateOnce(); } finally { loadingState = false; }
}

async function loadStateOnce() {
  let ok;
  if (rediscoverNext && isNative) {
    rediscoverNext = false;
    const found = await discoverServer();
    if (found && found !== API) { API = found; localStorage.setItem('pos_server_url', found); }
    ok = await ensureApi();
  } else ok = await ensureApi();
  if (!ok) {
    useCachedState();
    scheduleReconnect(false);
    return;
  }
  try {
    if (!apiToken && ['127.0.0.1','localhost'].includes(location.hostname)) {
      const pair = await fetchTimeout(API + '/api/pair', {}, 8000).then(x => x.json());
      apiToken = pair.token || apiToken || 'open'; localStorage.setItem('pos_server_token', apiToken);
    }
    const headers = apiToken ? { 'X-POS-Token': apiToken } : {};
    const r = await fetchTimeout(API + '/api/state', { headers }, 15000);
    if (r.status === 401) throw new Error('PAIRING_REQUIRED');
    if (!r.ok) throw new Error('SERVER_UNREACHABLE');
    const serverState = await r.json();
    if (offlineChanges) {
      // Edits made while the PC was unreachable: hand them over before showing the PC's copy.
      const flushed = await flushOffline();
      if (flushed) adoptServerState(flushed.state, false, flushed.rev);
      else { state = cloneState(offlineChanges.state); normalizeState(); syncedState = cloneState(offlineChanges.base); stateLoaded = true; scheduleFlushRetry(); }
    } else adoptServerState(serverState, false);
    restoreDraft();
    reconnectFailures = 0;
    try { const info = await fetchTimeout(API + '/api/info', {}, 8000).then(x => x.json()); if ($('lan-url')) $('lan-url').textContent = (info.addresses || []).map(ip => 'http://' + ip + ':' + info.port).join(' · ') || API; } catch (_) {}
    if ($('pair-token')) { try { $('pair-token').textContent = (await fetchTimeout(API + '/api/pair', {}, 8000).then(x => x.json())).token || 'Available only on the primary PC'; } catch (_) { $('pair-token').textContent = 'Available only on the primary PC'; } }
    connectSSE();
    setConn('live', true);
    refreshGitHubStatus();
    applyLanguage(state.settings.language);
  } catch (e) {
    useCachedState();
    setConn(e.message === 'PAIRING_REQUIRED' ? 'pair_required' : 'offline', false);
    refreshGitHubStatus();
    scheduleReconnect(e.message === 'PAIRING_REQUIRED');
    if ($('manual-connect-box')) $('manual-connect-box').style.display = 'block';
    if ($('manual-ip') && API) $('manual-ip').value = API;
  }
}

async function refreshGitHubStatus() {
  const el = $('github-sync-status');
  if (!el || !API) return;
  try {
    const response = await fetch(API + '/api/github/status', { headers: apiToken ? { 'X-POS-Token': apiToken } : {} });
    if (!response.ok) throw new Error('GitHub status is unavailable.');
    const result = await response.json();
    el.textContent = result.message + (result.updatedAt ? ' Last sync: ' + new Date(result.updatedAt).toLocaleString() + '.' : '');
    el.style.color = result.ok ? 'var(--ok)' : 'var(--muted)';
  } catch (e) { el.textContent = e.message; el.style.color = 'var(--muted)'; }
}

window.syncGitHubNow = async function() {
  const el = $('github-sync-status'), button = $('github-sync-btn');
  if (!API) { if (el) { el.textContent = 'Connect to the primary POS PC first (enter its address) to sync to GitHub.'; el.style.color = 'var(--bad)'; } return; }
  if (button) button.disabled = true;
  if (el) { el.textContent = 'Syncing POS data to the private GitHub repository…'; el.style.color = 'var(--muted)'; }
  try {
    const response = await fetch(API + '/api/github/sync', { method: 'POST', headers: apiToken ? { 'X-POS-Token': apiToken } : {} });
    let result = {};
    try { result = await response.json(); } catch (_) {}
    if (response.status === 401) result = { ok: false, message: 'The POS app on the PC is an older version that still requires a pairing token for GitHub sync. Install the latest POS version on the PC.' };
    else if (!result.message) result = { ...result, ok: false, message: result.error || ('GitHub sync failed (HTTP ' + response.status + ').') };
    if (el) { el.textContent = result.message + (result.updatedAt ? ' Last sync: ' + new Date(result.updatedAt).toLocaleString() + '.' : ''); el.style.color = result.ok ? 'var(--ok)' : 'var(--bad)'; }
  } catch (e) { if (el) { el.textContent = 'GitHub sync failed: ' + e.message; el.style.color = 'var(--bad)'; } }
  finally { if (button) button.disabled = false; }
};

window.connectManual = function() {
  const ip = $('manual-ip').value.trim();
  if (!ip) return;
  const url = ip.startsWith('http') ? ip : 'http://' + ip + ':3777';
  localStorage.setItem('pos_server_url', url);
  apiToken = ($('manual-token') ? $('manual-token').value.trim() : '') || 'open';
  localStorage.setItem('pos_server_token', apiToken);
  API = url;
  loadState();
};

window.enableLanSync = async function() {
  const status = $('sync-firewall-status');
  if (!ipcRenderer) { if (status) status.textContent = 'Run this on the primary Windows PC.'; return; }
  if (status) status.textContent = 'Requesting Windows firewall permission…';
  try {
    const result = await ipcRenderer.invoke('network:allowSync');
    if (status) status.textContent = result.ok ? 'Private-network access enabled. Reconnect the follower device.' : result.error;
  } catch (e) { if (status) status.textContent = 'Firewall setup failed: ' + e.message; }
};

// Apply a snapshot pushed by the primary PC. While our own edits are still on their way to the PC the snapshot is held back
// (applying it would momentarily wipe them from the screen); the answer to that save carries the merged result.
async function handleIncomingState(incoming, rev) {
  if (offlineChanges && pendingSaves === 0) {
    const v = localVersion;
    const flushed = await flushOffline();
    if (!flushed) { scheduleFlushRetry(); return; }
    if (v === localVersion && pendingSaves === 0) adoptServerState(flushed.state, true, flushed.rev);
    return;
  }
  if (rev != null && rev <= lastRev) return; // we already hold this snapshot or a newer one
  if (pendingSaves > 0) {
    if (rev == null) sseMissed = true;
    else if (!pendingSse || rev > pendingSse.rev) pendingSse = { rev, state: incoming };
    return;
  }
  adoptServerState(incoming, true, rev);
}

function connectSSE() {
  if (!API || !apiToken) return;
  if (eventStreamController) eventStreamController.abort();
  const controller = new AbortController(); eventStreamController = controller;
  (async () => {
    while (!controller.signal.aborted) {
      // One connection per loop turn. A silent watchdog restarts connections that went quiet (phone slept, Wi-Fi roamed):
      // the PC sends a keep-alive every 20 s, so 50 s without any bytes means the link is dead even though no error was raised.
      const conn = new AbortController(); sseConn = conn;
      const stop = () => conn.abort();
      controller.signal.addEventListener('abort', stop, { once: true });
      let lastBytes = sseLastBytes = Date.now();
      const watchdog = setInterval(() => { if (Date.now() - lastBytes > 50000) conn.abort(); }, 5000);
      try {
        const response = await fetch(API + '/api/events', { headers: { 'X-POS-Token': apiToken }, signal: conn.signal });
        if (!response.ok || !response.body) throw new Error('Sync connection rejected');
        setConn('live', true);
        const reader = response.body.getReader(), decoder = new TextDecoder(); let buffer = '';
        while (!controller.signal.aborted) {
          const { value, done } = await reader.read(); if (done) break;
          lastBytes = sseLastBytes = Date.now();
          buffer += decoder.decode(value, { stream: true });
          const chunks = buffer.split('\n\n'); buffer = chunks.pop() || '';
          for (const chunk of chunks) {
            const lines = chunk.split('\n');
            const data = lines.find(line => line.startsWith('data: ')); if (!data) continue;
            const idLine = lines.find(line => line.startsWith('id: '));
            const rev = idLine ? Number(idLine.slice(4)) : NaN;
            let incoming; try { incoming = JSON.parse(data.slice(6)); } catch (_) { continue; }
            await handleIncomingState(incoming, Number.isFinite(rev) ? rev : null);
          }
        }
        setConn('reconnecting', false);
      } catch (e) { if (controller.signal.aborted) return; setConn('reconnecting', false); }
      finally { clearInterval(watchdog); controller.signal.removeEventListener('abort', stop); if (sseConn === conn) sseConn = null; }
      await new Promise(resolve => setTimeout(resolve, 1200));
    }
  })();
}

async function saveState() {
  try { localStorage.setItem('pos_state_cache', JSON.stringify(state)); } catch (e) { console.error('Local save failed', e); }
  const proposed = cloneState(state);
  const version = ++localVersion;
  // While edits are still waiting for the PC they keep their original "server copy they were based on": a newer one would make
  // everything other devices added in the meantime look as if this device had deleted it.
  const base = offlineChanges ? offlineChanges.base : (syncedState ? cloneState(syncedState) : cloneState(state));
  if (!API || !apiToken) setOffline({ state: proposed, base });
  else {
    pendingSaves++;
    saveQueue = saveQueue.then(async () => {
      try {
        const response = await fetchTimeout(API + '/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-POS-Token': apiToken }, body: JSON.stringify({ state: proposed, baseState: base }) });
        if (!response.ok) throw new Error('Server save failed');
        const result = await response.json();
        setOffline(null);
        // Newest edit and nothing queued behind it: take over the PC's merged result so this device cannot drift from it
        // (a save that changed nothing on the PC is never broadcast, so without this a rejected edit would stay on screen).
        if (version === localVersion && pendingSaves === 1 && result.state) {
          const rev = result.rev != null ? Number(result.rev) : null;
          adoptServerState(result.state, true, rev);
          if (pendingSse && pendingSse.rev > lastRev) adoptServerState(pendingSse.state, true, pendingSse.rev);
          pendingSse = null;
          if (rev == null && sseMissed) { sseMissed = false; await refetchServerState(); }
        }
      } catch (e) {
        setOffline({ state: proposed, base });
        console.warn('Server save failed; local copy retained for sync retry', e);
        setConn('offline', false);
        scheduleFlushRetry();
      } finally { pendingSaves--; }
    });
    await saveQueue;
  }
  window.dispatchEvent(new Event('pos-state-saved'));
}

/* ---------- Portable shared-folder backup ---------- */
function backupStatus(message, good) {
  for (const id of ['backup-status', 'admin-backup-status']) {
    const el = $(id); if (!el) continue;
    el.textContent = message; el.style.color = good ? 'var(--ok)' : 'var(--bad)';
  }
}
// The password can be typed in the Admin tab or in Info & Cloud.
function backupPassword() {
  for (const id of ['admin-backup-password', 'backup-password']) { const el = $(id); if (el && el.value) return el.value; }
  return '';
}
function validateBackup(value) {
  if (!value || !Array.isArray(value.menu) || !Array.isArray(value.orders) || !value.settings) throw new Error('That file is not a valid POS backup.');
}
function base64FromBytes(bytes) {
  let binary = ''; const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  return btoa(binary);
}
function bytesFromBase64(value) { return Uint8Array.from(atob(value), c => c.charCodeAt(0)); }
async function deriveBackupKey(password, salt) {
  const material = await crypto.subtle.importKey('raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveKey']);
  return crypto.subtle.deriveKey({ name: 'PBKDF2', salt, iterations: 310000, hash: 'SHA-256' }, material, { name: 'AES-GCM', length: 256 }, false, ['encrypt', 'decrypt']);
}
async function encryptBackup(value) {
  const password = backupPassword();
  if (password.length < 12) throw new Error('Set an encryption password of at least 12 characters first.');
  const salt = crypto.getRandomValues(new Uint8Array(16)), iv = crypto.getRandomValues(new Uint8Array(12));
  const key = await deriveBackupKey(password, salt);
  const ciphertext = await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, new TextEncoder().encode(JSON.stringify(value)));
  return JSON.stringify({ format: 'RestaurantPOS-Encrypted-Backup-v1', kdf: 'PBKDF2-SHA256-310000', salt: base64FromBytes(salt), iv: base64FromBytes(iv), data: base64FromBytes(new Uint8Array(ciphertext)) });
}
async function decryptBackup(serialized) {
  const envelope = JSON.parse(serialized);
  if (envelope.format !== 'RestaurantPOS-Encrypted-Backup-v1') throw new Error('This is not an encrypted POS backup from this version.');
  const password = backupPassword();
  if (!password) throw new Error('Enter the backup encryption password first.');
  const key = await deriveBackupKey(password, bytesFromBase64(envelope.salt));
  const plaintext = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: bytesFromBase64(envelope.iv) }, key, bytesFromBase64(envelope.data));
  return JSON.parse(new TextDecoder().decode(plaintext));
}
window.downloadBackup = function() {
  encryptBackup(state).then(async serialized => {
    const d = new Date();
    const name = 'RestaurantPOS_Backup_' + d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0') + '.json';
    const blob = new Blob([serialized], { type: 'application/json' });
    // Android's WebView ignores download links, so hand the file to the system share sheet (Files, Drive, WhatsApp...) there.
    if (!ipcRenderer && typeof File !== 'undefined' && navigator.canShare) {
      const file = new File([blob], name, { type: 'application/json' });
      if (navigator.canShare({ files: [file] })) {
        try { await navigator.share({ files: [file], title: name }); backupStatus('Backup ready: ' + name, true); return; }
        catch (e) { if (e && e.name === 'AbortError') return; }
      }
    }
    const link = document.createElement('a'); link.href = URL.createObjectURL(blob); link.download = name; document.body.appendChild(link); link.click(); document.body.removeChild(link);
    setTimeout(() => URL.revokeObjectURL(link.href), 1000);
    backupStatus('Backup downloaded: ' + name, true);
  }).catch(e => backupStatus(e.message, false));
};
async function applyRestoredState(value) {
  validateBackup(value);
  ['tables', 'waiters', 'printers'].forEach(k => { if (!Array.isArray(value[k])) value[k] = []; });
  if (!confirm('Restore this backup? The POS data on all connected devices will be replaced by the backup.')) return;
  const base = syncedState ? cloneState(syncedState) : cloneState(state);
  state = value;
  if (API && apiToken) {
    const saved = await fetch(API + '/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-POS-Token': apiToken }, body: JSON.stringify({ state, baseState: base }) });
    if (!saved.ok) throw new Error('The primary server could not save restored data.');
    state = (await saved.json()).state;
  }
  rememberSyncedState(state); localStorage.setItem('pos_state_cache', JSON.stringify(state)); restoreDraft(); applyLanguage(state.settings.language || 'en'); render(); await saveState();
  backupStatus('Backup restored and synced to this POS server.', true);
}
document.addEventListener('change', e => {
  if (!/^(admin-)?restore-backup-file$/.test(e.target.id) || !e.target.files[0]) return;
    const reader = new FileReader();
  reader.onload = async () => { try { await applyRestoredState(await decryptBackup(reader.result)); } catch (err) { backupStatus('Restore failed: ' + err.message, false); } e.target.value = ''; };
  reader.readAsText(e.target.files[0]);
});

function render() {
  if ($('hdr-name')) $('hdr-name').textContent = state.settings.restaurantName || window.t('app_name');
  document.body.setAttribute('data-theme', state.settings.theme || 'light');
  renderWaiters(); renderTables(); renderCategories(); renderItems();
  renderCart(); renderKds(); renderOrders(); renderAdmin(); renderPrinters(); renderSettings();
}

function renderWaiters() {
  const s = $('waiter-select'); if (!s) return;
  
  if (!current.waiter && state.waiters.length > 0) {
    current.waiter = state.waiters[0];
  }
  
  s.innerHTML = '';
  state.waiters.forEach(w => {
    const o = document.createElement('option');
    o.value = w.id; o.textContent = w.name;
    if (current.waiter && current.waiter.id === w.id) o.selected = true;
    s.appendChild(o);
  });
  s.onchange = () => { 
    current.waiter = state.waiters.find(w => w.id === s.value) || null; 
    renderCart(); persistDraft();
  };
}

function renderTables() {
  const g = $('tables-grid'); if (!g) return; g.innerHTML = '';
  state.tables.forEach(t => {
    const busy = state.orders.find(o => o.tableId === t.id && o.status === 'open');
    const d = document.createElement('div');
    d.className = 'table ' + (busy ? 'busy' : 'free');
    d.textContent = t.name;
    d.onclick = () => {
      current.tableId = t.id; current.type = 'dine-in';
      const ex = state.orders.find(o => o.tableId === t.id && o.status === 'open');
      if (ex) {
        current.items = ex.items.slice();
        current.waiter = state.waiters.find(w => w.id === ex.waiterId) || current.waiter;
      }
      renderCart(); persistDraft();
    };
    g.appendChild(d);
  });
}

function renderCategories() {
  const c = $('cats'); if (!c) return;
  const cats = ['All', ...new Set(state.menu.map(m => m.category).filter(Boolean))];
  c.innerHTML = '';
  cats.forEach(cat => {
    const b = document.createElement('button');
    b.textContent = cat === 'All' ? window.t('menu') : cat;
    b.className = cat === activeCat ? 'active' : '';
    b.onclick = () => { activeCat = cat; renderCategories(); renderItems(); };
    c.appendChild(b);
  });
}

function renderItems() {
  const g = $('items'); if (!g) return; g.innerHTML = '';
  const list = state.menu.filter(m => activeCat === 'All' || m.category === activeCat);
  if (!list.length) { g.innerHTML = '<div class="empty">' + esc(window.t('no_items')) + '</div>'; return; }
  list.forEach(m => {
    const d = document.createElement('div'); d.className = 'item';
    d.innerHTML = '<div class="name">' + esc(m.name) + '</div><div class="price">$' + Number(m.price).toFixed(2) + '</div>';
    d.onclick = () => addToCart(m);
    g.appendChild(d);
  });
}

function renderCart() {
  const c = $('cart-list'); if (!c) return;
  const info = $('order-waiter');
  if (!current.tableId && current.type !== 'takeout') {
    c.innerHTML = '<div class="empty">' + esc(window.t('no_items')) + '</div>';
    if (info) info.textContent = '';
    updateTotals(); return;
  }
  const t = state.tables.find(x => x.id === current.tableId);
  if (info) info.textContent = '· ' + (current.waiter ? current.waiter.name : '—') + ' · ' + (current.type === 'takeout' ? window.t('takeout') : (t ? t.name : ''));
  if (!current.items.length) { c.innerHTML = '<div class="empty">' + esc(window.t('no_items')) + '</div>'; updateTotals(); return; }
  c.innerHTML = '';
  current.items.forEach((it, idx) => {
    const d = document.createElement('div'); d.className = 'cart-item';
    d.innerHTML = '<div class="info"><b>' + esc(it.name) + '</b>' +
      (it.note ? '<div class="note">' + esc(it.note) + '</div>' : '') +
      '<div class="muted">$' + Number(it.price).toFixed(2) + '</div></div>' +
      '<div class="qty"><button data-i="' + idx + '" data-d="-1">−</button><span>' + it.qty + '</span>' +
      '<button data-i="' + idx + '" data-d="1">+</button></div>' +
      '<button class="btn sm bad" data-rm="' + idx + '">×</button>';
    c.appendChild(d);
  });
  c.querySelectorAll('button[data-d]').forEach(b => b.onclick = () => changeQty(+b.dataset.i, +b.dataset.d));
  c.querySelectorAll('button[data-rm]').forEach(b => b.onclick = () => removeItem(+b.dataset.rm));
  updateTotals();
}

function updateTotals() {
  const sub = current.items.reduce((s, i) => s + i.price * i.qty, 0);
  const rate = Number(state.settings.taxRate || 0) / 100;
  if ($('subtotal')) $('subtotal').textContent = '$' + sub.toFixed(2);
  if ($('tax')) $('tax').textContent = '$' + (sub * rate).toFixed(2);
  if ($('total')) $('total').textContent = '$' + (sub * (1 + rate)).toFixed(2);
}

function addToCart(m) {
  if (!current.tableId && current.type !== 'takeout') { alert(window.t('select_table_first')); return; }
  const ex = current.items.find(i => i.id === m.id);
  if (ex) ex.qty++;
  else current.items.push({ id: m.id, name: m.name, price: m.price, qty: 1, note: '' });
  renderCart(); persistDraft();
}
function changeQty(i, d) { const it = current.items[i]; if (!it) return; it.qty += d; if (it.qty <= 0) current.items.splice(i, 1); renderCart(); persistDraft(); }
function removeItem(i) { current.items.splice(i, 1); renderCart(); persistDraft(); }

async function sendToKitchen() {
  if (!current.items.length) { alert(window.t('cart_empty')); return; }
  if (!current.waiter) { alert(window.t('pick_waiter')); return; }
  const t = state.tables.find(x => x.id === current.tableId);
  const order = {
    id: 'o' + Date.now(), tableId: current.tableId, tableName: t ? t.name : window.t('takeout'),
    type: current.type, waiterId: current.waiter.id, waiterName: current.waiter.name,
    items: current.items.slice(), created: Date.now(), status: 'open', prepped: []
  };
  state.orders.push(order);
  if (state.settings.autoPrintKitchen) printKitchen(order);
  current = { tableId: null, type: 'dine-in', waiter: current.waiter, items: [] };
  persistDraft();
  const saving = saveState();
  render();
  await saving;
}

function renderKds() {
  const s = $('kds-summary'); if (!s) return;
  const active = state.orders.filter(o => o.status === 'open');
  const counts = {};
  active.forEach(o => o.items.forEach(i => { counts[i.name] = (counts[i.name] || 0) + i.qty; }));
  let html = '<div class="stat"><b>' + active.length + '</b><span>' + esc(window.t('active')) + '</span></div>';
  Object.keys(counts).forEach(n => { html += '<div class="stat"><b>' + counts[n] + '</b><span>' + esc(n) + '</span></div>'; });
  s.innerHTML = html;
  const list = $('kds-list'); if (!list) return; list.innerHTML = '';
  if (!active.length) { list.innerHTML = '<div class="card"><div class="empty">' + esc(window.t('no_active_orders')) + '</div></div>'; return; }
  active.forEach(o => {
    const el = Math.floor((Date.now() - o.created) / 1000);
    const mins = Math.floor(el / 60), secs = el % 60;
    const cls = mins < 5 ? 'ok' : mins < 10 ? 'warn' : 'bad';
    const card = document.createElement('div'); card.className = 'order-card';
    let itemsHtml = '';
    o.items.forEach((it, i) => {
      const pre = o.prepped.indexOf(i) !== -1;
      itemsHtml += '<li style="' + (pre ? 'opacity:.4;text-decoration:line-through' : '') + '">' +
        '<label style="display:inline-flex;gap:8px;align-items:center;cursor:pointer;color:inherit;margin:0;text-transform:none;letter-spacing:0;font-weight:400">' +
        '<input type="checkbox" data-o="' + o.id + '" data-i="' + i + '" ' + (pre ? 'checked' : '') + ' style="width:auto">' +
        '<b>' + it.qty + '×</b> ' + esc(it.name) +
        (it.note ? ' <span class="note">(' + esc(it.note) + ')</span>' : '') +
        '</label></li>';
    });
    card.innerHTML =
      '<div class="order-head"><div>' +
      '<span class="badge ' + (o.type === 'takeout' ? 'takeout' : '') + '">' +
      (o.type === 'takeout' ? esc(window.t('takeout')) : esc(o.tableName)) + '</span> ' +
      '<span style="font-weight:700;margin-inline-start:8px">#' + o.id.slice(-4) + '</span></div>' +
      '<div class="row" style="align-items:center;gap:8px">' +
      '<span class="timer ' + cls + '">' + mins + ':' + (secs < 10 ? '0' : '') + secs + '</span>' +
      '<span class="muted">' + esc(o.waiterName) + '</span></div></div>' +
      '<ul class="order-items">' + itemsHtml + '</ul>' +
      '<div class="row"><button class="btn ok" data-bump="' + o.id + '">' + esc(window.t('bump')) + '</button>' +
      '<button class="btn primary" data-paid="' + o.id + '">' + esc(window.t('mark_paid')) + '</button></div>';
    list.appendChild(card);
  });
  list.querySelectorAll('input[type=checkbox]').forEach(cb => {
    cb.onchange = () => {
      const o = state.orders.find(x => x.id === cb.dataset.o); if (!o) return;
      const i = +cb.dataset.i, idx = o.prepped.indexOf(i);
      if (idx === -1) o.prepped.push(i); else o.prepped.splice(idx, 1);
      saveState(); renderKds();
    };
  });
  list.querySelectorAll('button[data-bump]').forEach(b => {
    b.onclick = async () => {
      const o = state.orders.find(x => x.id === b.dataset.bump); if (!o) return;
      o.status = 'done'; o.doneAt = Date.now();
      await saveState(); render();
    };
  });
  list.querySelectorAll('button[data-paid]').forEach(b => {
    b.onclick = async () => {
      const o = state.orders.find(x => x.id === b.dataset.paid); if (!o) return;
      if (o.status === 'paid') return;
      if (!confirm(window.t('payment_question'))) return;
      if (o.status === 'paid') return;
      
      o.status = 'paid'; o.paidAt = Date.now(); o.doneAt = Date.now();
      await saveState(); render();
      
      try { await printReceipt(o); } catch (err) { console.error('Print failed:', err); }
    };
  });
}

function renderOrders() {
  const c = $('orders-list'); if (!c) return;
  const done = state.orders.filter(o => o.status === 'done' || o.status === 'paid').sort((a, b) => b.doneAt - a.doneAt);
  if (!done.length) { c.innerHTML = '<div class="empty">' + esc(window.t('no_completed_orders')) + '</div>'; return; }
  c.innerHTML = '';
  done.slice(0, 50).forEach(o => {
    const d = document.createElement('div'); d.className = 'order-card';
    let items = o.items.map(i => i.qty + '× ' + esc(i.name)).join(', ');
    const paidPill = o.status === 'paid' ? '<span class="pill ok">' + esc(window.t('paid')) + '</span> ' : '';
    d.innerHTML = '<div class="order-head"><div>' +
      '<span class="badge ' + (o.type === 'takeout' ? 'takeout' : '') + '">' +
      (o.type === 'takeout' ? esc(window.t('takeout')) : esc(o.tableName)) + '</span> ' +
      '<span style="font-weight:700;margin-inline-start:8px">#' + o.id.slice(-4) + '</span> ' + paidPill + '</div>' +
      '<div class="muted">' + esc(o.waiterName) + ' · ' + new Date(o.doneAt).toLocaleString() + '</div></div>' +
      '<div class="order-items">' + items + '</div>' +
      '<div class="row"><button class="btn sm" data-recall="' + o.id + '">' + esc(window.t('recall')) + '</button>' +
      '<button class="btn sm ghost" data-print="' + o.id + '">' + esc(window.t('reprint')) + '</button></div>';
    c.appendChild(d);
  });
  c.querySelectorAll('button[data-recall]').forEach(b => {
    b.onclick = async () => {
      const o = state.orders.find(x => x.id === b.dataset.recall); if (!o) return;
      o.status = 'open'; delete o.doneAt; delete o.paidAt;
      await saveState(); render();
    };
  });
  c.querySelectorAll('button[data-print]').forEach(b => {
    b.onclick = () => { const o = state.orders.find(x => x.id === b.dataset.print); if (o) printReceipt(o); };
  });
}

function renderAdmin() {
  const t = $('admin-tables');
  if (t) {
    t.innerHTML = '';
    state.tables.forEach(tb => {
      const d = document.createElement('div'); d.className = 'list-row';
      d.innerHTML = '<div class="lr-main"><div class="lr-title">' + esc(tb.name) + '</div></div><button class="btn sm bad" data-rm-t="' + tb.id + '">' + esc(window.t('remove')) + '</button>';
      t.appendChild(d);
    });
    t.querySelectorAll('button[data-rm-t]').forEach(b => { b.onclick = async () => { state.tables = state.tables.filter(x => x.id !== b.dataset.rmT); await saveState(); render(); }; });
  }
  const m = $('admin-menu');
  if (m) {
    m.innerHTML = '';
    state.menu.forEach(mi => {
      const d = document.createElement('div'); d.className = 'list-row';
      d.innerHTML = '<div class="lr-main"><div class="lr-title">' + esc(mi.name) + '</div><div class="lr-sub">$' + Number(mi.price).toFixed(2) + ' · ' + esc(mi.category || '') + '</div></div><button class="btn sm bad" data-rm-m="' + mi.id + '">' + esc(window.t('remove')) + '</button>';
      m.appendChild(d);
    });
    m.querySelectorAll('button[data-rm-m]').forEach(b => { b.onclick = async () => { state.menu = state.menu.filter(x => x.id !== b.dataset.rmM); await saveState(); render(); }; });
  }
  const w = $('admin-waiters');
  if (w) {
    w.innerHTML = '';
    state.waiters.forEach(wa => {
      const d = document.createElement('div'); d.className = 'list-row';
      d.innerHTML = '<div class="lr-main"><div class="lr-title">' + esc(wa.name) + '</div></div><button class="btn sm bad" data-rm-w="' + wa.id + '">' + esc(window.t('remove')) + '</button>';
      w.appendChild(d);
    });
    w.querySelectorAll('button[data-rm-w]').forEach(b => { b.onclick = async () => { state.waiters = state.waiters.filter(x => x.id !== b.dataset.rmW); await saveState(); render(); }; });
  }
}

async function renderPrinters() {
  const ui = $('printers-ui'); if (!ui) return;
  
  if (!ipcRenderer) {
    ui.innerHTML = '<p class="muted">Native printing is only available in the Windows app. On Android, the standard print dialog will appear.</p>';
    return;
  }

  try {
    const printers = await ipcRenderer.invoke('print:list');
    const selected = state.settings.printerName || '';
    
    let html = '<label data-i18n="select_printer">Select Printer</label><select id="os-printer-select" style="margin-bottom:16px">';
    html += `<option value="">(Windows Default)</option>`;
    printers.forEach(p => {
      html += `<option value="${esc(p.name)}" ${p.name === selected ? 'selected' : ''}>${esc(p.name)} ${p.isDefault ? '(Default)' : ''}</option>`;
    });
    html += '</select>';
    html += '<button class="btn primary" id="save-printer-btn" data-i18n="save_settings">Save Printer</button>';
    ui.innerHTML = html;

    if ($('save-printer-btn')) {
      $('save-printer-btn').onclick = async () => {
        state.settings.printerName = $('os-printer-select').value;
        await saveState();
        alert(window.t('saved'));
      };
    }
  } catch (e) {
    ui.innerHTML = '<p class="muted">Failed to load printers. Make sure you are running the Windows app.</p>';
  }
}

function renderSettings() {
  showAppVersion();
  if ($('server-info')) $('server-info').textContent = API || '-';
  if ($('lan-url')) $('lan-url').textContent = API || '-';
  // Synced updates arrive at any moment; never overwrite a settings form the user is in the middle of editing.
  if (settingsDirty) return;
  if ($('set-name')) $('set-name').value = state.settings.restaurantName || '';
  if ($('set-wifiname')) $('set-wifiname').value = state.settings.wifiName || '';
  if ($('set-wifipass')) $('set-wifipass').value = state.settings.wifiPassword || '';
  if ($('set-tax')) $('set-tax').value = state.settings.taxRate || 0;
  if ($('set-github-repo')) $('set-github-repo').value = state.settings.githubRepo || 'papayasds-ai/POS';
  if ($('set-auto-print')) $('set-auto-print').checked = state.settings.autoPrint !== false;
  if ($('set-auto-print-kitchen')) $('set-auto-print-kitchen').checked = !!state.settings.autoPrintKitchen;
}
let settingsDirtyTimer = null;
document.addEventListener('input', e => {
  if (!e.target || !/^set-/.test(e.target.id || '')) return;
  settingsDirty = true;
  clearTimeout(settingsDirtyTimer); settingsDirtyTimer = setTimeout(() => { settingsDirty = false; }, 120000); // give up protecting an abandoned edit
});

/* ---------- Printing ---------- */
// Ticket paper is 55 mm wide: ~30 monospace characters at 10px.
const RECEIPT_COLS = 30;
const RULE = '-'.repeat(RECEIPT_COLS);
// Ticket height follows its content (wrapped lines included) so there is no blank tail.
function receiptHeightMm(txt) {
  const rows = String(txt).split('\n').reduce((n, l) => n + Math.max(1, Math.ceil(l.length / RECEIPT_COLS)), 0);
  return Math.ceil(rows * 3.2 + 8);
}
// 55 mm wide PDF. Courier 7.5 pt = 1.59 mm per character, so a full 30-column line is 47.6 mm and fits the 49 mm text area
// without wrapping (the old 8 pt font wrapped every full-width line in two, which made the ticket very tall).
function makeReceiptPdf(txt) {
  const { jsPDF } = window.jspdf;
  const measure = new jsPDF({ unit: 'mm', format: [55, 200] });
  measure.setFont('courier', 'normal'); measure.setFontSize(7.5);
  const lines = measure.splitTextToSize(String(txt), 49);
  const doc = new jsPDF({ unit: 'mm', format: [55, Math.ceil(lines.length * 3.05 + 8)] });
  doc.setFont('courier', 'normal'); doc.setFontSize(7.5);
  doc.text(lines, 3, 5);
  return doc;
}
function buildReceiptText(order) {
  const s = state.settings || {};
  const W = RECEIPT_COLS;
  const pad = (a, n) => String(a).padEnd(n);
  const money = n => '$' + Number(n).toFixed(2);
  const L = [];
  L.push((s.restaurantName || 'Restaurant').toUpperCase());
  L.push(RULE);
  L.push(window.t('order_hash', { n: order.id.slice(-4) }) + '  ' + new Date(order.created).toLocaleString());
  L.push(window.t('type') + ': ' + (order.type === 'takeout' ? window.t('takeout') : order.tableName));
  L.push(window.t('waiter') + ': ' + order.waiterName);
  L.push(RULE);
  let sub = 0;
  order.items.forEach(it => {
    sub += it.price * it.qty;
    L.push(pad(it.qty + 'x ' + it.name, W - 9) + money(it.price * it.qty));
    if (it.note) L.push('   > ' + it.note);
  });
  const rate = Number(s.taxRate || 0) / 100;
  const tax = sub * rate;
  L.push(RULE);
  L.push(pad(window.t('subtotal'), W - 9) + money(sub));
  L.push(pad(window.t('tax'), W - 9) + money(tax));
  L.push(pad(window.t('total').toUpperCase(), W - 9) + money(sub + tax));
  L.push(RULE);
  if (order.type !== 'takeout' && (s.wifiName || s.wifiPassword)) {
    L.push('Wi-Fi: ' + (s.wifiName || ''));
    if (s.wifiPassword) L.push('Pass:  ' + s.wifiPassword);
    L.push(RULE);
  }
  L.push(window.t('thank_you'));
  return L.join('\n');
}

function buildKitchenText(order) {
  const L = [];
  L.push('** ' + window.t('kitchen_ticket').toUpperCase() + ' **');
  L.push(RULE);
  L.push('#' + order.id.slice(-4) + '  ' + new Date(order.created).toLocaleTimeString());
  L.push((order.type === 'takeout' ? window.t('takeout') : order.tableName) + ' - ' + order.waiterName);
  L.push(RULE);
  order.items.forEach(it => {
    L.push(it.qty + 'x ' + it.name);
    if (it.note) L.push('  > ' + it.note);
  });
  return L.join('\n');
}

function getReceiptFileName(order) {
  let filename = 'Receipt';
  if (order) {
    const d = new Date(order.created || Date.now());
    const dateStr = d.getFullYear() + '-' + String(d.getMonth()+1).padStart(2,'0') + '-' + String(d.getDate()).padStart(2,'0');
    const timeStr = String(d.getHours()).padStart(2,'0') + '-' + String(d.getMinutes()).padStart(2,'0');
    filename = `Ticket-${order.id.slice(-4)}_${dateStr}_${timeStr}`;
  }
  return filename.replace(/[/\\?%*:|"<>]/g, '-');
}

function buildReceiptHtml(txt, order) {
  const filename = getReceiptFileName(order);
  return `<!DOCTYPE html><html><head><meta charset="utf-8"><title>${filename}</title><style>@page { margin: 0; size: 55mm ${receiptHeightMm(txt)}mm; } html,body{margin:0;} body{font-family:"Courier New",monospace;font-size:10px;line-height:12px;white-space:pre-wrap;word-break:break-word;padding:2mm;width:55mm;box-sizing:border-box;background:white;color:black;}</style></head><body>${esc(txt)}</body></html>`;
}

// A ticket is handled once: repeat taps, retries and duplicate triggers within 15 s are ignored (a failed print can be retried).
const recentPrints = new Map();
async function guardedPrint(key, fn) {
  const last = recentPrints.get(key);
  if (last && Date.now() - last < 15000) return true;
  recentPrints.set(key, Date.now());
  try {
    const ok = await fn();
    if (ok === false) recentPrints.delete(key);
    return ok;
  } catch (e) { recentPrints.delete(key); throw e; }
}
function printReceipt(order) { return guardedPrint('receipt:' + (order && order.id), () => printReceiptNow(order)); }
async function printReceiptNow(order) {
  if (!order || order.status !== 'paid' || !order.paidAt) {
    alert('Receipts can only be printed or saved after the order is fully paid.');
    return false;
  }
  const txt = buildReceiptText(order);
  const filename = getReceiptFileName(order);

  if (ipcRenderer) {
    // Chromium renders the receipt, so Arabic is shaped and ordered correctly.
    const made = await ipcRenderer.invoke('pdf:fromHtml', { html: buildReceiptHtml(txt, order) });
    if (!made || !made.ok) {
      alert('Could not create the receipt PDF: ' + ((made && made.error) || 'unknown error'));
      return false;
    }
    await ipcRenderer.invoke('save:pdf', { base64: made.base64, filename: filename });
    return true;
  }

  if (window.jspdf) {
    const doc = makeReceiptPdf(txt);
    const b64 = doc.output('datauristring').split(',')[1];

    if (ipcRenderer) {
      await ipcRenderer.invoke('save:pdf', { base64: b64, filename: filename });
    } else if (API) {
      try {
        const sent = await fetch(API + '/api/remote-print', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'X-POS-Token': apiToken },
          body: JSON.stringify({ orderId: order.id, base64: b64, filename: filename, text: txt, html: buildReceiptHtml(txt, order) })
        });
        if (!sent.ok) throw new Error('The PC refused the ticket (' + sent.status + ')');
        return; 
      } catch (e) {
        console.error('Remote print failed', e);
      }
    }
    
    if (!ipcRenderer) {
      const shared = /[\u0600-\u06FF]/.test(txt) ? false : await sharePdf(order, doc);
      if (!shared) {
        const html = buildReceiptHtml(txt, order);
        printAndroid(html);
      }
    }
  } else {
    alert("PDF library not loaded. Check internet connection.");
  }
  return true;
}

function printKitchen(order) { return guardedPrint('kitchen:' + (order && order.id), () => printKitchenNow(order)); }
async function printKitchenNow(order) {
  const txt = buildKitchenText(order);
  const filename = 'Kitchen-' + getReceiptFileName(order);
  const printerName = state.settings.printerName || null; 
  
  if (ipcRenderer) {
    if (printerName) {
      const html = buildReceiptHtml(txt, order);
      await ipcRenderer.invoke('print:html', { html, printerName, width: '55mm', title: filename });
    } else {
      if (window.jspdf) {
        try {
          const doc = makeReceiptPdf(txt);
          const b64 = doc.output('datauristring').split(',')[1];
          await ipcRenderer.invoke('save:pdf', { base64: b64, filename: filename });
        } catch (err) {
          alert("PDF generation failed: " + err.message);
        }
      }
    }
  } else {
    printAndroid(buildReceiptHtml(txt, order));
  }
}

async function sharePdf(order, doc = null) {
  if (!window.jspdf) {
    alert("PDF library not loaded.");
    return false;
  }
  try {
    if (!doc) {
        const txt = buildReceiptText(order);
        doc = makeReceiptPdf(txt);
    }
    const filename = getReceiptFileName(order) + '.pdf';
    const pdfBlob = doc.output('blob');
    
    if (typeof File !== 'undefined') {
      const file = new File([pdfBlob], filename, { type: 'application/pdf' });
      if (navigator.canShare && navigator.canShare({ files: [file] })) {
        await navigator.share({ files: [file], title: filename, text: 'Receipt' });
        return true;
      }
    }
    
    const url = URL.createObjectURL(pdfBlob);
    const a = document.createElement('a');
    a.href = url; a.download = filename;
    document.body.appendChild(a); a.click();
    document.body.removeChild(a); URL.revokeObjectURL(url);
    return true;
  } catch (e) {
    console.error("PDF Share failed:", e);
    alert("PDF Share failed: " + e.message);
    return false;
  }
}

function printAndroid(html) {
  const iframe = document.createElement('iframe');
  iframe.style.position = 'fixed'; iframe.style.right = '0'; iframe.style.bottom = '0';
  iframe.style.width = '0'; iframe.style.height = '0'; iframe.style.border = '0';
  document.body.appendChild(iframe);
  iframe.contentWindow.document.open();
  iframe.contentWindow.document.write(html);
  iframe.contentWindow.document.close();
  iframe.contentWindow.focus();
  setTimeout(() => { iframe.contentWindow.print(); }, 500);
  setTimeout(() => { document.body.removeChild(iframe); }, 5000);
}

/* ---------- Update Checker ---------- */
function parseVer(v) { const m = String(v || '').match(/\d+(?:\.\d+)*/); return m ? m[0].split('.').map(Number) : null; }
// >0 when a is newer than b; 0 when equal or unknown.
function cmpVer(a, b) {
  const x = parseVer(a), y = parseVer(b); if (!x || !y) return 0;
  for (let i = 0; i < Math.max(x.length, y.length); i++) { const d = (x[i] || 0) - (y[i] || 0); if (d) return d; }
  return 0;
}
async function getAppVersion() {
  try {
    if (ipcRenderer) { const v = await ipcRenderer.invoke('app:getVersion'); return v || null; }
    const AppPlugin = window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.App;
    if (AppPlugin && typeof AppPlugin.getInfo === 'function') { const info = await AppPlugin.getInfo(); return (info && info.version) || null; }
  } catch (_) {}
  return null;
}
async function showAppVersion() {
  const el = $('app-version'); if (!el) return;
  const v = await getAppVersion();
  el.textContent = v ? 'Installed version: v' + v : 'Installed version: unknown';
}
window.checkForUpdates = async function() {
  showAppVersion();
  const status = $('update-status');
  if (!status) return;
  status.textContent = 'Checking for updates...';
  status.style.color = 'var(--muted)';
  
  if (ipcRenderer) {
    try {
      const res = await ipcRenderer.invoke('app:checkForUpdates');
      if (res.ok && res.updateInfo && cmpVer(res.updateInfo.version, res.currentVersion) > 0) {
        status.innerHTML = `Latest Version: <b>${esc(res.updateInfo.version)}</b><br><button class="btn primary" id="install-update-btn" style="margin-top:10px;">Download & Install Windows Update</button>`;
        status.style.color = 'var(--text)';
        const installBtn = document.getElementById('install-update-btn');
        if (installBtn) installBtn.addEventListener('click', installUpdate);
      } else if (res.ok) {
        status.textContent = `App is up to date (v${res.currentVersion}).`;
        status.style.color = 'var(--ok)';
      } else {
        status.textContent = 'Update check failed: ' + res.error;
        status.style.color = 'var(--bad)';
      }
    } catch (e) {
      status.textContent = 'Update check failed: ' + e.message;
      status.style.color = 'var(--bad)';
    }
  } else {
    const repo = state.settings.githubRepo || 'papayasds-ai/POS';
    try {
      const r = await fetch(`https://api.github.com/repos/${repo}/releases/latest`);
      if (!r.ok) throw new Error('Repo not found or no releases');
      const data = await r.json();
      const version = data.name || data.tag_name;
      // Prefer the native wrapper's platform when present, then use browser hints.
      // Some Windows WebViews expose an Android-looking UA string; never let that
      // override an explicit Windows/desktop platform signal.
      const platform = (() => {
        try {
          if (window.Capacitor && typeof window.Capacitor.getPlatform === 'function') {
            const nativePlatform = String(window.Capacitor.getPlatform()).toLowerCase();
            if (nativePlatform && nativePlatform !== 'web') return nativePlatform;
          }
        } catch (_) {}
        if (window.electronAPI || ipcRenderer) return 'windows';
        const hints = [navigator.userAgentData && navigator.userAgentData.platform, navigator.platform, navigator.userAgent]
          .filter(Boolean).map(x => String(x).toLowerCase());
        if (hints.some(x => /windows|win32|win64/.test(x))) return 'windows';
        if (hints.some(x => /android/.test(x))) return 'android';
        if (hints.some(x => /mac|darwin/.test(x))) return 'mac';
        if (hints.some(x => /linux/.test(x))) return 'linux';
        return hints.join(' ');
      })();
      const assets = data.assets || [];
      let asset, label;
      if (platform.includes('win')) { asset = assets.find(a => /\.exe$/i.test(a.name) && !/blockmap/i.test(a.name)) || assets.find(a => /\.msi$/i.test(a.name)); label = 'Download Windows Installer'; }
      else if (platform.includes('android')) { asset = assets.find(a => /\.apk$/i.test(a.name)); label = 'Download APK'; }
      else if (platform.includes('mac') || platform.includes('darwin')) { asset = assets.find(a => /\.dmg$/i.test(a.name)); label = 'Download macOS Installer'; }
      else if (platform.includes('linux')) { asset = assets.find(a => /\.appimage$/i.test(a.name)) || assets.find(a => /\.deb$/i.test(a.name)); label = 'Download Linux App'; }
      
      const installed = await getAppVersion();
      if (installed && cmpVer(version, installed) <= 0) {
        status.textContent = `App is up to date (v${installed}).`;
        status.style.color = 'var(--ok)';
      } else if (asset && /^https:\/\/github\.com\//i.test(asset.browser_download_url || '')) {
        status.innerHTML = `Installed: <b>${installed ? 'v' + esc(installed) : 'unknown'}</b><br>Latest Version: <b>${esc(version)}</b><br><a href="${esc(asset.browser_download_url)}" class="btn primary" style="margin-top:10px;display:inline-block;text-decoration:none">${label}</a>`;
        status.style.color = 'var(--text)';
      } else {
        status.textContent = 'No update file found for this platform.';
        status.style.color = 'var(--bad)';
      }
    } catch (e) {
      status.textContent = 'Update check failed: ' + e.message;
      status.style.color = 'var(--bad)';
    }
  }
};

window.installUpdate = async function() {
  if (!ipcRenderer) return;
  const status = $('update-status');
  if (status) { status.textContent = 'Downloading Windows update…'; status.style.color = 'var(--muted)'; }
  try {
    const result = await ipcRenderer.invoke('app:installUpdate');
    if (result && !result.ok && status) { status.textContent = 'Update download failed: ' + result.error; status.style.color = 'var(--bad)'; }
  } catch (e) { if (status) { status.textContent = 'Update download failed: ' + e.message; status.style.color = 'var(--bad)'; } }
};

function showModal(txt, order) {
  if (!order || order.status !== 'paid' || !order.paidAt) {
    alert('A receipt preview is available after the order is fully paid.');
    return;
  }
  const bg = $('modal'); if (!bg) return;
  $('modal-body').innerHTML = '<div class="print-preview">' + esc(txt) + '</div>';
  bg.classList.add('show');
  const closeBtn = $('modal-close');
  const printBtn = $('modal-print');
  if (closeBtn) closeBtn.onclick = null; // Remove any old handler
  if (printBtn) printBtn.onclick = null;
  if (closeBtn) closeBtn.addEventListener('click', () => bg.classList.remove('show'));
  if (printBtn) printBtn.addEventListener('click', () => {
    bg.classList.remove('show');
    printReceipt(order);
  });
}

/* ---------- Actions ---------- */
async function addTable() {
  const name = $('new-table-name').value.trim(); if (!name) return;
  state.tables.push({ id: 't' + Date.now(), name });
  $('new-table-name').value = '';
  await saveState(); render();
}
async function addMenuItem() {
  const name = $('new-item-name').value.trim();
  const price = parseFloat($('new-item-price').value);
  const cat = $('new-item-cat').value.trim() || 'Other';
  if (!name || isNaN(price)) return;
  state.menu.push({ id: 'm' + Date.now(), name, price, category: cat });
  $('new-item-name').value = ''; $('new-item-price').value = ''; $('new-item-cat').value = '';
  await saveState(); render();
}
async function addWaiter() {
  const name = $('new-waiter-name').value.trim(); if (!name) return;
  state.waiters.push({ id: 'w' + Date.now(), name, pin: $('new-waiter-pin').value.trim() });
  $('new-waiter-name').value = ''; $('new-waiter-pin').value = '';
  await saveState(); render();
}
async function saveSettings() {
  state.settings.restaurantName = $('set-name').value.trim();
  state.settings.wifiName = $('set-wifiname').value.trim();
  state.settings.wifiPassword = $('set-wifipass').value.trim();
  state.settings.taxRate = parseFloat($('set-tax').value) || 0;
  state.settings.githubRepo = $('set-github-repo').value.trim();
  state.settings.autoPrint = $('set-auto-print').checked;
  state.settings.autoPrintKitchen = $('set-auto-print-kitchen').checked;
  state.settings.language = window.APP_LANG || 'en';
  settingsDirty = false; clearTimeout(settingsDirtyTimer);
  await saveState(); applyLanguage(state.settings.language);
  alert(window.t('saved'));
}

/* ---------- Boot ---------- */
try {
  document.querySelectorAll('nav button').forEach(btn => {
    btn.onclick = () => {
      document.querySelectorAll('nav button').forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
      btn.classList.add('active');
      const el = $('tab-' + btn.dataset.tab); if (el) el.classList.add('active');
      if (btn.dataset.tab === 'printers') renderPrinters();
    };
  });

  if ($('type-dinein')) $('type-dinein').onclick = () => { current.type = 'dine-in'; $('type-dinein').classList.add('primary'); $('type-takeout').classList.remove('primary'); renderCart(); persistDraft(); };
  if ($('type-takeout')) $('type-takeout').onclick = () => { current.type = 'takeout'; current.tableId = null; $('type-takeout').classList.add('primary'); $('type-dinein').classList.remove('primary'); renderCart(); persistDraft(); };
  if ($('send-btn')) $('send-btn').onclick = sendToKitchen;
  if ($('clear-btn')) $('clear-btn').onclick = () => { current.items = []; renderCart(); persistDraft(); };
  if ($('theme-btn')) $('theme-btn').onclick = async () => {
    state.settings.theme = state.settings.theme === 'dark' ? 'light' : 'dark';
    await saveState(); applyLanguage(state.settings.language || 'en');
  };
  if ($('lang-select')) $('lang-select').onchange = async () => {
    const lang = $('lang-select').value;
    state.settings.language = lang;
    window.APP_LANG = lang;
    await saveState(); applyLanguage(lang);
  };
  if ($('add-table-btn')) $('add-table-btn').onclick = addTable;
  if ($('add-item-btn')) $('add-item-btn').onclick = addMenuItem;
  if ($('add-waiter-btn')) $('add-waiter-btn').onclick = addWaiter;
  if ($('save-settings-btn')) $('save-settings-btn').onclick = saveSettings;
  if ($('copy-pair-token')) $('copy-pair-token').onclick = async () => { const token = $('pair-token').textContent.trim(); try { await navigator.clipboard.writeText(token); $('copy-pair-token').textContent = 'Copied'; setTimeout(() => $('copy-pair-token').textContent = 'Copy', 1500); } catch (_) { alert('Select and copy the pairing token shown above.'); } };
  if ($('enable-sync-firewall-btn')) $('enable-sync-firewall-btn').onclick = enableLanSync;
  if ($('wipe-data-btn')) $('wipe-data-btn').onclick = async () => {
    if (!confirm(window.t('wipe_confirm1'))) return;
    if (!confirm(window.t('wipe_confirm2'))) return;
    // Deleting through the normal save path lets the PC and OneDrive merge it like any other edit, so every device follows.
    state.orders = []; state.tables = []; state.menu = []; state.waiters = [];
    current = { tableId: null, type: 'dine-in', waiter: null, items: [] };
    persistDraft();
    const saving = saveState();
    render();
    await saving;
    alert(window.t('wipe_done'));
  };
  if ($('forget-server-btn')) $('forget-server-btn').onclick = () => {
    localStorage.removeItem('pos_server_url');
    localStorage.removeItem('pos_server_token'); apiToken = 'open'; if ($('manual-token')) $('manual-token').value = '';
    API = isNative ? '' : location.origin;
    alert(window.t('forget_pc'));
    if (isNative || ipcRenderer) loadState();
  };
  if ($('print-preview-btn')) $('print-preview-btn').onclick = () => {
    if (!current.items.length) { alert(window.t('cart_empty')); return; }
    const t = state.tables.find(x => x.id === current.tableId);
    const prev = { id: 'preview', tableName: t ? t.name : window.t('takeout'), type: current.type, waiterName: current.waiter ? current.waiter.name : '—', items: current.items, created: Date.now() };
    showModal(buildReceiptText(prev), prev);
  };
  
  if ($('download-pdf-btn')) $('download-pdf-btn').onclick = () => {
    if (!current.items.length) { alert(window.t('cart_empty')); return; }
    const t = state.tables.find(x => x.id === current.tableId);
    const prev = { id: 'preview', tableName: t ? t.name : window.t('takeout'), type: current.type, waiterName: current.waiter ? current.waiter.name : '—', items: current.items, created: Date.now() };
    sharePdf(prev);
  };

  window.addEventListener('online', () => nudgeConnection(true));
  document.addEventListener('visibilitychange', () => { if (!document.hidden) nudgeConnection(false); });
  window.APP_LANG = localStorage.getItem('pos_lang') || 'en';
  if ($('manual-token')) $('manual-token').value = apiToken;
  applyLanguage(window.APP_LANG);
  loadState();
} catch (err) {
  window.onerror('Boot Error: ' + err.message, '', 0);
}

setInterval(() => { if (state.orders && state.orders.some(o => o.status === 'open')) renderKds(); }, 1000);
