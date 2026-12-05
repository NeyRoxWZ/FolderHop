/* FolderHop site: i18n, reveals, and a pretend Mac running FolderHop. No dependencies. */
(() => {
  "use strict";
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------------- i18n ---------------- */
  const FR = {
    "nav.features": "Fonctionnalités", "nav.demo": "Démo", "nav.privacy": "Confidentialité", "nav.download": "Télécharger",
    "hero.eyebrow": "Gratuit · Open source · macOS 14 et plus",
    "hero.title": "Chaque fenêtre Enregistrer, directement dans le bon dossier.",
    "hero.lead": "FolderHop vit dans votre barre des menus. Quand vous enregistrez ou ouvrez un fichier, cliquez sur une fenêtre Finder — ou appuyez sur ⌃G — et la fenêtre saute dans ce dossier. Il apprend même où vous rangez d'habitude.",
    "cta.download": "Télécharger pour Mac", "cta.demo": "Essayer la démo",
    "f1.t": "Cliquez sur une fenêtre Finder", "f1.p": "Pendant l'enregistrement, chaque fenêtre Finder reçoit un calque cliquable avec le nom de son dossier. Un clic, et vous y êtes.",
    "f2.t": "Appuyez sur ⌃G", "f2.p": "Sautez vers la fenêtre Finder de devant au clavier. Seulement quand une fenêtre d'enregistrement est affichée : vos apps gardent ⌃G.",
    "f3.t": "Il se souvient", "f3.p": "Deux PDF rangés dans Factures depuis la même app ? La fenêtre suivante s'ouvre dans Factures. Par app, par type de fichier, sans rien régler.",
    "f4.t": "Un panneau à côté", "f4.p": "Fenêtres Finder, dossier habituel, récents et favoris, juste à côté de la fenêtre. ⌃1 à ⌃9 pour choisir.",
    "demo.t": "Essayez, ici même.", "demo.p": "Un faux Mac. Déplacez les fenêtres, appuyez sur ⌘S dans TextEdit, puis cliquez sur une fenêtre Finder.",
    "demo.pm": "Faites défiler pour voir FolderHop en action.", "demo.save": "Enregistrer…",
    "sheet.as": "Enregistrer :", "sheet.tags": "Tags :", "sheet.where": "Où :", "sheet.cancel": "Annuler", "sheet.save": "Enregistrer",
    "step1": "Appuyez sur ⌘S (ou le bouton Enregistrer)", "step2": "Cliquez sur une fenêtre Finder, ou ⌃G", "step3": "Enregistrez 2 fois au même endroit, puis ⌘S",
    "priv.t": "Privé, par conception.", "priv.1t": "Jamais vos fichiers", "priv.1p": "FolderHop ne connaît que des chemins de dossiers. Il ne lit jamais le contenu de vos fichiers.",
    "priv.2t": "Jamais vos frappes", "priv.2p": "Aucune frappe n'est enregistrée. Il n'écoute que ses raccourcis.",
    "priv.3t": "Hors ligne", "priv.3p": "Seule connexion : la vérification des mises à jour, une fois par jour, désactivable. Pas de compte, pas de statistiques.",
    "dl.t": "Prêt à sauter ?", "dl.p": "Gratuit, pour toujours. Fonctionne dans toutes les apps qui utilisent les fenêtres Enregistrer et Ouvrir standard du Mac.",
    "dl.req": "macOS 14 Sonoma ou plus récent · Apple silicon et Intel", "dl.brew": "ou avec Homebrew", "dl.copy": "Copier", "dl.copied": "Copié",
    "foot.issue": "Signaler un problème",
  };
  const T = {
    en: {
      jumped: (f) => `FolderHop → ${f}`, usual: (f) => `Usual folder: ${f}`, saved: (f) => `Saved in ${f}`, noFinder: "No Finder window",
      groups: { finder: "Finder windows", suggested: "Suggested", recents: "Recents", favorites: "Favorites" }, usualTag: "Usual", copied: "Copied",
      caps: [
        "This is TextEdit. You want to save the invoice in Invoices.",
        "⌘S: the Save window opens in Documents, as usual.",
        "FolderHop puts a layer on each Finder window, and a panel next to the dialog.",
        "Tap the Invoices window…",
        "…and the Save window jumps there. The file name is kept.",
        "Save twice in Invoices and FolderHop learns it…",
        "…next time, the Save window opens there by itself.",
      ],
    },
    fr: {
      jumped: (f) => `FolderHop → ${f}`, usual: (f) => `Dossier habituel : ${f}`, saved: (f) => `Enregistré dans ${f}`, noFinder: "Aucune fenêtre Finder",
      groups: { finder: "Fenêtres Finder", suggested: "Suggéré", recents: "Récents", favorites: "Favoris" }, usualTag: "Habituel", copied: "Copié",
      caps: [
        "Voici TextEdit. Vous voulez ranger la facture dans Factures.",
        "⌘S : la fenêtre Enregistrer s'ouvre dans Documents, comme d'habitude.",
        "FolderHop pose un calque sur chaque fenêtre Finder, et un panneau à côté.",
        "Touchez la fenêtre Factures…",
        "…et la fenêtre Enregistrer saute dedans. Le nom du fichier est gardé.",
        "Enregistrez deux fois dans Factures et FolderHop le retient…",
        "…la fois suivante, la fenêtre s'ouvre directement au bon endroit.",
      ],
    },
  };
  const EN = {};
  $$("[data-i18n]").forEach((el) => (EN[el.dataset.i18n] = el.textContent));
  let lang = localStorage.getItem("lang") || ((navigator.language || "en").startsWith("fr") ? "fr" : "en");
  const L = () => T[lang];
  // Folder names shown in the demo
  const NAMES = { fr: { Documents: "Documents", Invoices: "Factures", Clients: "Clients", Desktop: "Bureau", Downloads: "Téléchargements", Pictures: "Images", Notes: "Notes" } };
  const nm = (n) => (lang === "fr" && NAMES.fr[n]) || n;

  function applyLang() {
    document.documentElement.lang = lang;
    $$("[data-i18n]").forEach((el) => { el.textContent = (lang === "fr" ? FR : EN)[el.dataset.i18n] ?? EN[el.dataset.i18n]; });
    $("#lang").textContent = lang === "fr" ? "EN" : "FR";
    if (typeof render === "function") render();
  }
  $("#lang").addEventListener("click", () => { lang = lang === "fr" ? "en" : "fr"; localStorage.setItem("lang", lang); applyLang(); });

  /* ---------------- reveal + nav ---------------- */
  const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } }), { rootMargin: "0px 0px -8% 0px" });
  $$(".reveal").forEach((el) => {
    const sibs = [...el.parentElement.children].filter((c) => c.classList.contains("reveal"));
    el.style.setProperty("--d", `${Math.min(sibs.indexOf(el), 4) * 0.08}s`);
    io.observe(el);
  });
  const nav = $("#nav");
  const wm = $(".wordmark");
  const onScroll = () => {
    nav.classList.toggle("scrolled", scrollY > 20);
    const r = wm.getBoundingClientRect();
    wm.style.setProperty("--wm", Math.max(0, Math.min(1, (innerHeight - r.top) / (r.height + 80))).toFixed(3));
    if (touchMode) scrollScene();
  };

  $("#copyBrew").addEventListener("click", async (e) => {
    const btn = e.currentTarget;
    try { await navigator.clipboard.writeText(btn.querySelector("code").textContent); } catch { return; }
    btn.classList.add("copied");
    btn.querySelector(".copy").textContent = L().copied;
    setTimeout(() => { btn.classList.remove("copied"); btn.querySelector(".copy").textContent = lang === "fr" ? FR["dl.copy"] : EN["dl.copy"]; }, 1600);
  });

  /* ---------------- the pretend Mac ---------------- */
  const screen = $("#screen"), wrap = $("#screenWrap");
  const W = 1000, H = 625;
  let scale = 1;
  // Phones show a 620-unit-wide window into the 1000-unit screen and pan to the action.
  const VIEW = { w: 620, h: 600 };
  const fit = () => { scale = wrap.clientWidth / (touchMode ? VIEW.w : W); screen.style.setProperty("--s", scale); };
  const focus = (cx, cy) => {
    screen.style.setProperty("--tx", Math.max(0, Math.min(W - VIEW.w, cx - VIEW.w / 2)));
    screen.style.setProperty("--ty", Math.max(0, Math.min(H - VIEW.h, cy - VIEW.h / 2)));
  };
  new ResizeObserver(() => fit()).observe(wrap);

  const FOLDER = '<svg viewBox="0 0 48 40"><path d="M3 7a4 4 0 0 1 4-4h11l4 4h19a4 4 0 0 1 4 4v22a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4z" fill="#62b4f7"/><path d="M3 13h42v20a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4z" fill="#86c8fb"/></svg>';
  const FILE = '<svg viewBox="0 0 34 42"><path d="M3 3h20l8 8v28H3z" fill="#fff" stroke="#c9c9c9"/><path d="M23 3v8h8" fill="#eee" stroke="#c9c9c9"/><path d="M8 20h18M8 25h18M8 30h12" stroke="#d9d9d9" stroke-width="2"/></svg>';
  const SMALL = '<svg viewBox="0 0 20 16"><path d="M1 3a2 2 0 0 1 2-2h4.5l2 2H17a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2z"/></svg>';

  const fresh = () => ({
    Desktop: { f: {}, files: [] },
    Documents: { f: { Clients: { f: { Dupont: { f: {}, files: [] }, Martin: { f: {}, files: [] } }, files: [] }, Invoices: { f: {}, files: ["Invoice 2039.rtf", "Invoice 2040.rtf"] }, Notes: { f: {}, files: [] } }, files: ["Budget.numbers"] },
    Downloads: { f: {}, files: [] },
    Pictures: { f: {}, files: [] },
  });
  let tree = fresh();
  const node = (path) => path.split("/").reduce((n, p, i) => (i === 0 ? tree[p] : n?.f[p]), null);
  const last = (path) => path.split("/").pop();

  const state = { open: false, where: "Documents", saves: [], recents: [], invoice: 2041, z: 10 };
  const finders = $$(".finder");
  const te = $("#te");

  function renderFinder(win) {
    const path = win.dataset.path, n = node(path);
    $(".title", win).textContent = nm(last(path));
    $(".back", win).disabled = !path.includes("/");
    $(".side", win).innerHTML = `<b>${lang === "fr" ? "Favoris" : "Favorites"}</b>` + ["Desktop", "Documents", "Downloads", "Pictures"]
      .map((p) => `<span data-go="${p}" class="${path === p ? "on" : ""}">${SMALL}${nm(p)}</span>`).join("");
    $(".items", win).innerHTML =
      Object.keys(n.f).map((k) => `<div class="item" data-dir="${k}">${FOLDER}<span>${nm(k)}</span></div>`).join("") +
      n.files.map((k) => `<div class="item file">${FILE}<span>${k}</span></div>`).join("");
    $(".ovl-tag", win).textContent = nm(last(path));
  }

  function usualFolder() {
    const l = state.saves.slice(-5);
    for (let i = l.length - 1; i >= 0; i--) if (l.filter((p) => p === l[i]).length >= 2) return l[i];
    return null;
  }

  function frontFinder() { return finders.slice().sort((a, b) => (+b.style.zIndex || 0) - (+a.style.zIndex || 0))[0]; }

  function renderPanel() {
    const panel = $("#panel"), g = L().groups, seen = new Set();
    const rows = [];
    const add = (paths, group) => paths.forEach((p) => { if (p && !seen.has(p)) { seen.add(p); rows.push({ p, group }); } });
    add(finders.slice().sort((a, b) => (+b.style.zIndex || 0) - (+a.style.zIndex || 0)).map((f) => f.dataset.path), "finder");
    add([usualFolder()], "suggested");
    add(state.recents.slice(0, 3), "recents");
    add(["Desktop"], "favorites");
    let html = "", cur = "", n = 0;
    for (const r of rows) {
      if (r.group !== cur) { cur = r.group; html += `<h6>${g[cur]}</h6>`; }
      n++;
      html += `<button class="fh-row" data-jump="${r.p}">${SMALL}<span>${nm(last(r.p))}${r.group === "suggested" ? `<span class="usual">${L().usualTag}</span>` : ""}<small>~/${r.p.split("/").map(nm).join("/")}</small></span><kbd>⌃${n}</kbd></button>`;
    }
    panel.innerHTML = html;
    placePanel();
  }

  function placePanel() {
    const panel = $("#panel"), x = te.offsetLeft + te.offsetWidth + 10;
    panel.style.left = (x + 210 <= W - 6 ? x : te.offsetLeft - 220) + "px";
    panel.style.top = Math.max(32, te.offsetTop) + "px";
  }

  function render() {
    finders.forEach(renderFinder);
    $("#whereName").textContent = nm(last(state.where));
    $(".doc-h").textContent = `Invoice #${state.invoice}`;
    $(".textedit .title").textContent = `Invoice ${state.invoice}.rtf`;
    renderPanel();
    if (touchMode) $("#caption").textContent = L().caps[sceneNow] || "";
  }

  let toastTimer;
  function toast(text) {
    const t = $("#toast");
    t.textContent = text; t.classList.add("show");
    clearTimeout(toastTimer); toastTimer = setTimeout(() => t.classList.remove("show"), 1700);
  }

  function steps(n) {
    $$("#steps li").forEach((li) => {
      const s = +li.dataset.step;
      li.classList.toggle("done", s < n); li.classList.toggle("now", s === n);
    });
  }
  let stepNow = 1;
  const step = (n) => { if (n > stepNow) { stepNow = n; steps(n); } };

  function front(win) { win.style.zIndex = ++state.z; $$(".win").forEach((w) => w.classList.toggle("front", w === win)); if (state.open) renderPanel(); }

  function openDialog() {
    if (state.open) return;
    state.open = true; state.where = "Documents";
    front(te);
    screen.classList.add("dialog-open");
    $("#mbFh").classList.add("on");
    $("#sheet").setAttribute("aria-hidden", "false");
    render();
    step(2);
    const usual = usualFolder();
    if (usual) setTimeout(() => { if (state.open && state.where === "Documents") { jump(usual, true); step(4); } }, 450);
  }

  function closeDialog() {
    state.open = false;
    screen.classList.remove("dialog-open");
    $("#mbFh").classList.remove("on");
    $("#sheet").setAttribute("aria-hidden", "true");
  }

  function jump(path, auto) {
    if (!state.open) return;
    state.where = path;
    state.recents = [path, ...state.recents.filter((p) => p !== path)];
    $("#whereName").textContent = nm(last(path));
    const pop = $("#where");
    pop.classList.remove("jump"); void pop.offsetWidth; pop.classList.add("jump");
    toast(auto ? L().usual(nm(last(path))) : L().jumped(nm(last(path))));
    renderPanel();
    if (!auto) step(3);
  }

  function save() {
    if (!state.open) return;
    const name = ($("#fname").value.trim() || `Invoice ${state.invoice}`) + ".rtf";
    const n = node(state.where);
    if (!n.files.includes(name)) n.files.push(name);
    state.saves.push(state.where);
    toast(L().saved(nm(last(state.where))));
    closeDialog();
    state.invoice++;
    $("#fname").value = `Invoice ${state.invoice}`;
    render();
    finders.filter((f) => f.dataset.path === state.where).forEach((f) => {
      const it = $$(".item", f).find((i) => i.textContent === name);
      if (it) { it.classList.add("sel"); setTimeout(() => it.classList.remove("sel"), 1400); }
    });
  }

  /* ---- interactions (pointer devices) ---- */
  screen.addEventListener("pointerdown", (e) => {
    const win = e.target.closest(".win");
    if (win && !e.target.closest(".ovl")) front(win);
    const bar = e.target.closest(".titlebar");
    if (!bar || e.target.closest("button")) return;
    const startX = e.clientX, startY = e.clientY, x0 = win.offsetLeft, y0 = win.offsetTop;
    bar.setPointerCapture(e.pointerId);
    win.classList.add("dragging");
    const move = (ev) => {
      const x = Math.min(W - 60, Math.max(-win.offsetWidth + 80, x0 + (ev.clientX - startX) / scale));
      const y = Math.min(H - 70, Math.max(26, y0 + (ev.clientY - startY) / scale));
      win.style.left = x + "px"; win.style.top = y + "px";
      if (win === te) placePanel();
    };
    const up = () => { win.classList.remove("dragging"); bar.removeEventListener("pointermove", move); bar.removeEventListener("pointerup", up); };
    bar.addEventListener("pointermove", move);
    bar.addEventListener("pointerup", up);
  });

  screen.addEventListener("click", (e) => {
    const t = e.target;
    if (t.closest("#saveBtn")) return openDialog();
    if (t.closest("#cancelBtn")) return closeDialog();
    if (t.closest("#okBtn")) return save();
    const ovl = t.closest(".ovl");
    if (ovl) return jump(ovl.parentElement.dataset.path);
    const row = t.closest("[data-jump]");
    if (row) return jump(row.dataset.jump);
    const win = t.closest(".finder");
    if (!win) return;
    const go = t.closest("[data-go]");
    if (go) { win.dataset.path = go.dataset.go; return renderFinder(win), state.open && renderPanel(); }
    if (t.closest(".back")) { win.dataset.path = win.dataset.path.split("/").slice(0, -1).join("/"); return renderFinder(win), state.open && renderPanel(); }
    $$(".item", win).forEach((i) => i.classList.toggle("sel", i === t.closest(".item")));
  });
  screen.addEventListener("dblclick", (e) => {
    const it = e.target.closest("[data-dir]"), win = e.target.closest(".finder");
    if (!it || !win) return;
    win.dataset.path += "/" + it.dataset.dir;
    renderFinder(win);
    if (state.open) renderPanel();
  });

  let demoVisible = false;
  new IntersectionObserver(([e]) => (demoVisible = e.isIntersecting), { threshold: 0.35 }).observe(wrap);
  addEventListener("keydown", (e) => {
    if (!demoVisible || touchMode) return;
    const k = e.key.toLowerCase();
    if ((e.metaKey || e.ctrlKey) && k === "s") { e.preventDefault(); openDialog(); return; }
    if (!state.open) return;
    if (e.ctrlKey && k === "g") { e.preventDefault(); jump(frontFinder().dataset.path); return; }
    if (e.ctrlKey && /^[1-9]$/.test(e.key)) { const r = $$("#panel [data-jump]")[+e.key - 1]; if (r) { e.preventDefault(); jump(r.dataset.jump); } return; }
    if (k === "escape") closeDialog();
    if (k === "enter") { e.preventDefault(); save(); }
  });

  /* ---- scroll-driven version (phones, tablets) ---- */
  let touchMode = matchMedia("(max-width: 760px), (hover: none)").matches;
  let sceneNow = -1;
  const cursor = $("#cursor");
  const pointAt = (el, dx = 0.5, dy = 0.5) => {
    const r = el.getBoundingClientRect(), s = screen.getBoundingClientRect();
    return [(r.left - s.left + r.width * dx) / scale, (r.top - s.top + r.height * dy) / scale];
  };
  // Where the camera looks in each scene (screen units)
  const FOCI = [[515, 315], [600, 300], [640, 300], [330, 300], [400, 300], [600, 300], [600, 300]];
  const moveCursor = (el, dx, dy, click) => {
    const [x, y] = pointAt(el, dx, dy);
    cursor.style.opacity = 1;
    cursor.style.transform = `translate(${x}px, ${y}px)`;
    if (click) { cursor.classList.remove("click"); void cursor.offsetWidth; cursor.classList.add("click"); }
  };
  function resetDemo() {
    tree = fresh();
    Object.assign(state, { saves: [], recents: [], invoice: 2041, where: "Documents" });
    $("#fname").value = "Invoice 2041";
    closeDialog();
    $$(".ovl").forEach((o) => o.classList.remove("hover"));
    $("#f1").dataset.path = "Documents/Invoices"; $("#f2").dataset.path = "Documents/Clients";
    cursor.style.opacity = 0;
    render();
  }
  function setScene(n) {
    if (n === sceneNow) return;
    sceneNow = n;
    resetDemo();
    const f1o = $("#f1 .ovl");
    if (n >= 1) { openDialog(); moveCursor($("#saveBtn"), 0.4, 0.6, n === 1); }
    if (n >= 3) { f1o.classList.add("hover"); moveCursor($("#f1"), 0.25, 0.55); }
    if (n >= 4) { f1o.classList.remove("hover"); jump("Documents/Invoices"); moveCursor($("#f1"), 0.25, 0.55, n === 4); }
    if (n >= 5) { save(); openDialog(); jump("Documents/Invoices"); save(); moveCursor($("#saveBtn"), 0.4, 0.6, n === 5); }
    if (n >= 6) { openDialog(); moveCursor($("#okBtn"), 0.5, 0.5); }
    $("#caption").textContent = L().caps[n];
    focus(...FOCI[n]);
  }
  const scroller = $("#scroller");
  function scrollScene() {
    const r = scroller.getBoundingClientRect();
    const p = Math.max(0, Math.min(0.999, -r.top / (r.height - innerHeight * 0.8)));
    setScene(Math.floor(p * 7));
  }
  matchMedia("(max-width: 760px), (hover: none)").addEventListener("change", (e) => {
    touchMode = e.matches; sceneNow = -1; fit();
    if (!touchMode) focus(VIEW.w / 2, VIEW.h / 2);
    resetDemo(); onScroll();
  });

  addEventListener("scroll", onScroll, { passive: true });
  fit();
  applyLang();
  steps(1);
  onScroll();
  if (reduced) $$(".reveal").forEach((el) => el.classList.add("in"));
})();
