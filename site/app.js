/* FolderHop site: i18n, reveals, and a pretend Mac running FolderHop. No dependencies. */
(() => {
  "use strict";
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------------- i18n ---------------- */
  const FR = {
    "nav.features": "Fonctionnalités", "nav.demo": "Démo", "nav.privacy": "Confidentialité", "nav.download": "Télécharger",
    "hero.eyebrow": "Gratuit · Open source · macOS 14+",
    "hero.title": "Le bon dossier, en un clic.",
    "hero.lead": "FolderHop fait sauter chaque fenêtre Enregistrer ou Ouvrir dans le dossier voulu : cliquez sur une fenêtre Finder ou appuyez sur ⌃G. Il apprend même où vous rangez d'habitude.",
    "cta.download": "Télécharger pour Mac", "cta.demo": "Essayer la démo",
    "demo.label": "Démo en direct", "demo.t": "Essayez, ici même.", "demo.save": "Enregistrer…",
    "step1": "Appuyez sur ⌘S dans TextEdit", "step2": "Cliquez sur une fenêtre Finder", "step3": "Enregistrez 2 fois, puis ⌘S",
    "sheet.as": "Enregistrer :", "sheet.tags": "Tags :", "sheet.where": "Où :", "sheet.cancel": "Annuler", "sheet.save": "Enregistrer",
    "feat.label": "Ce qu'il fait", "feat.t": "Quatre façons d'arriver au bon endroit.",
    "f1.t": "Cliquez sur une fenêtre Finder", "f1.p": "Pendant l'enregistrement, chaque fenêtre Finder affiche le nom de son dossier. Un clic, et la fenêtre y est.",
    "f2.t": "Appuyez sur ⌃G", "f2.p": "Saute vers la fenêtre Finder de devant. Seulement quand une fenêtre d'enregistrement est ouverte : vos apps gardent ⌃G.",
    "f3.t": "Il se souvient", "f3.p": "Deux PDF rangés dans Factures depuis une app ? La fenêtre suivante s'ouvre dans Factures. Par app, par type de fichier.",
    "f4.t": "Un panneau à côté", "f4.p": "Fenêtres Finder, dossier habituel, récents et favoris, juste à côté de la fenêtre. ⌃1 à ⌃9 pour choisir.",
    "f5.t": "Dans toutes vos apps", "f5.p": "Toutes les apps qui utilisent les fenêtres Enregistrer et Ouvrir standard du Mac. Rien à configurer.",
    "f6.t": "Un secours pour les autres", "f6.p": "Blender, GIMP et les apps à fenêtres maison : ⌃G copie le chemin pour vous.",
    "viz.usual": "Habituel", "viz.recents": "Récents", "viz.copied": "Chemin copié", "viz.inv": "Factures", "viz.cli": "Clients",
    "priv.label": "Confidentialité", "priv.t": "Privé, par conception.",
    "priv.1t": "Jamais vos fichiers", "priv.1p": "FolderHop ne connaît que des chemins de dossiers. Il ne lit jamais le contenu de vos fichiers.",
    "priv.2t": "Jamais vos frappes", "priv.2p": "Aucune frappe n'est enregistrée. Il n'écoute que ses propres raccourcis.",
    "priv.3t": "Hors ligne", "priv.3p": "Une vérification des mises à jour par jour, désactivable. Pas de compte, pas de statistiques.",
    "dl.t": "Prêt à sauter ?", "dl.p": "Gratuit, pour toujours. macOS 14 Sonoma ou plus, Apple silicon et Intel.",
    "dl.first": "Premier lancement : macOS ne peut pas vérifier les apps non vendues par Apple. Ouvrez Réglages Système › Confidentialité et sécurité et cliquez sur « Ouvrir quand même ». Une seule fois.",
    "dl.brew": "ou avec Homebrew", "dl.copy": "Copier", "foot.issue": "Signaler un problème",
  };
  const T = {
    en: {
      jumped: (f) => `FolderHop → ${f}`, usual: (f) => `Usual folder: ${f}`, saved: (f) => `Saved in ${f}`, noFinder: "No Finder window",
      groups: { finder: "Finder windows", suggested: "Suggested", recents: "Recents", favorites: "Favorites" }, usualTag: "Usual", copied: "Copied",
      tips: { save: "Click Save… or press ⌘S", finder: "Click a Finder window — or press ⌃G", ok: "Now click Save", again: "Save again into the same folder",
        watch: "Press ⌘S once more and watch", remembered: "FolderHop remembered. Click Save" },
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
      tips: { save: "Cliquez sur Enregistrer… ou ⌘S", finder: "Cliquez sur une fenêtre Finder — ou ⌃G", ok: "Cliquez sur Enregistrer", again: "Enregistrez encore au même endroit",
        watch: "Refaites ⌘S et regardez", remembered: "FolderHop s'en souvient. Enregistrez" },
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
  const qLang = new URLSearchParams(location.search).get("lang");
  let lang = (qLang === "fr" || qLang === "en" ? qLang : null) || localStorage.getItem("lang") || ((navigator.language || "en").startsWith("fr") ? "fr" : "en");
  const L = () => T[lang];
  // Folder names shown in the demo
  const NAMES = { fr: { Documents: "Documents", Invoices: "Factures", Clients: "Clients", Desktop: "Bureau", Downloads: "Téléchargements", Pictures: "Images", Notes: "Notes" } };
  const nm = (n) => (lang === "fr" && NAMES.fr[n]) || n;

  function applyLang() {
    document.documentElement.lang = lang;
    $$("[data-i18n]").forEach((el) => { el.textContent = (lang === "fr" ? FR : EN)[el.dataset.i18n] ?? EN[el.dataset.i18n]; });
    $("#lang").textContent = lang === "fr" ? "EN" : "FR";
    if (typeof render === "function") { render(); guide(); }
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
  const SQ = "M23 1h18c13 0 22 9 22 22v18c0 13-9 22-22 22H23C10 63 1 54 1 41V23C1 10 10 1 23 1z";
  const DOCK = [
    ["Finder", `<defs><linearGradient id="fdL" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fb3ff"/><stop offset="1" stop-color="#0b6cf0"/></linearGradient><clipPath id="fdC"><path d="${"SQ"}"/></clipPath></defs>
      <g clip-path="url(#fdC)"><rect width="64" height="64" fill="#eef5ff"/><path d="M0 0h34c-5 10-6 21-3 32-3 0-5 1-5 3s2 3 6 3c1 9 4 17 8 26H0z" fill="url(#fdL)"/></g>
      <path d="M20 20v8M44 20v8" stroke="#0d2747" stroke-width="3.4" stroke-linecap="round"/><path d="M16 42c10 8 22 8 32 0" fill="none" stroke="#0d2747" stroke-width="3" stroke-linecap="round"/>`, true],
    ["Safari", `<defs><linearGradient id="sfB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5fd0ff"/><stop offset="1" stop-color="#1572e8"/></linearGradient></defs>
      <path d="${"SQ"}" fill="#fff"/><circle cx="32" cy="32" r="24" fill="url(#sfB)"/><circle cx="32" cy="32" r="21" fill="none" stroke="#fff" stroke-width="1.2" stroke-dasharray="1.2 3.2" opacity=".85"/>
      <path d="M44 20 29 29 35 35z" fill="#ff3b30"/><path d="M20 44 29 29 35 35z" fill="#fff"/>`],
    ["Mail", `<defs><linearGradient id="mlB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6fd2ff"/><stop offset="1" stop-color="#1879f2"/></linearGradient></defs>
      <path d="${"SQ"}" fill="url(#mlB)"/><rect x="13" y="19" width="38" height="27" rx="4" fill="#fff"/><path d="M14 21l18 14 18-14" fill="none" stroke="#9fc8f5" stroke-width="2.4" stroke-linejoin="round"/>`],
    ["Notes", `<path d="${"SQ"}" fill="#fff"/><path d="M1 23C1 10 10 1 23 1h18c13 0 22 9 22 22v-6H1z" fill="#ffd52e"/><rect x="1" y="13" width="62" height="9" fill="#ffd52e"/>
      <path d="M12 32h40M12 41h40M12 50h28" stroke="#d6d6d6" stroke-width="2"/>`],
    ["TextEdit", `<path d="${"SQ"}" fill="#f2f2f2"/><rect x="15" y="10" width="34" height="44" rx="2" fill="#fff" stroke="#d0d0d0"/>
      <path d="M20 19h20M20 25h24M20 31h22M20 37h16" stroke="#9a9a9a" stroke-width="2"/><path d="M50 18 34 46l-3 6 5-4 16-28z" fill="#3a3a3c"/><path d="M50 18l2 2" stroke="#ffcc00" stroke-width="3"/>`, true],
    ["System Settings", `<defs><linearGradient id="stB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#bfbfc4"/><stop offset="1" stop-color="#7d7d84"/></linearGradient></defs>
      <path d="${"SQ"}" fill="url(#stB)"/><circle cx="32" cy="32" r="16" fill="none" stroke="#3a3a3f" stroke-width="7" stroke-dasharray="4.2 2.1"/><circle cx="32" cy="32" r="11" fill="#d9d9de"/><circle cx="32" cy="32" r="4" fill="#5a5a60"/>`],
    "sep",
    ["Trash", `<path d="M17 16h30l-3 42H20z" fill="rgba(255,255,255,.55)" stroke="rgba(0,0,0,.35)"/><path d="M14 16h36" stroke="rgba(0,0,0,.4)" stroke-width="2.4" stroke-linecap="round"/>
      <path d="M26 24v28M32 24v28M38 24v28" stroke="rgba(0,0,0,.22)" stroke-width="1.4"/>`],
  ];
  $("#dock").innerHTML = DOCK.map((d) => d === "sep" ? '<i class="sep"></i>'
    : `<span class="${d[2] ? "run" : ""}" title="${d[0]}"><svg viewBox="0 0 64 64">${d[1].replaceAll("SQ", SQ)}</svg></span>`).join("");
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
  /* guiding bubble (pointer devices): always says what to do next */
  const tip = $("#tip");
  function guide() {
    if (touchMode) return;
    const t = L().tips;
    let target = null, text = "";
    $$(".pulse").forEach((el) => el.classList.remove("pulse"));
    if (!state.open) {
      if (state.memoryShown) { tip.classList.remove("show"); return; }
      target = $("#saveBtn");
      text = state.saves.length === 0 ? t.save : usualFolder() ? t.watch : t.again;
    } else if (state.auto) { target = $("#okBtn"); text = t.remembered; }
    else if (!state.jumped) { target = $("#f1"); text = t.finder; }
    else { target = $("#okBtn"); text = t.ok; }
    target.classList.add("pulse");
    tip.textContent = text;
    const s = screen.getBoundingClientRect(), r = target.getBoundingClientRect();
    const box = { x: (r.left - s.left) / scale, y: (r.top - s.top) / scale, w: r.width / scale, h: r.height / scale };
    if (target.id === "f1") { box.w = Math.min(box.w, te.offsetLeft - box.x); }
    const tw = Math.min(230, tip.offsetWidth || 200), th = tip.offsetHeight || 40;
    const below = box.y + box.h + th + 16 < H - 70;
    const x = Math.max(8, Math.min(W - tw - 8, box.x + box.w / 2 - tw / 2));
    const y = below ? box.y + box.h + 12 : box.y - th - 12;
    tip.dataset.side = below ? "below" : "above";
    tip.style.setProperty("--ax", `${Math.max(14, Math.min(tw - 26, box.x + box.w / 2 - x - 6))}px`);
    tip.style.transform = `translate(${x}px, ${y}px)`;
    tip.classList.add("show");
  }

  let stepNow = 1;
  const step = (n) => { if (n > stepNow) { stepNow = n; steps(n); } };

  function front(win) { win.style.zIndex = ++state.z; $$(".win").forEach((w) => w.classList.toggle("front", w === win)); if (state.open) renderPanel(); }

  function openDialog() {
    if (state.open) return;
    state.open = true; state.where = "Documents"; state.jumped = false; state.auto = false;
    front(te);
    screen.classList.add("dialog-open");
    $("#mbFh").classList.add("on");
    $("#sheet").setAttribute("aria-hidden", "false");
    render();
    step(2);
    const usual = usualFolder();
    if (usual) setTimeout(() => { if (state.open && state.where === "Documents") { jump(usual, true); step(4); } }, 450);
    guide();
  }

  function closeDialog() {
    state.open = false;
    screen.classList.remove("dialog-open");
    $("#mbFh").classList.remove("on");
    $("#sheet").setAttribute("aria-hidden", "true");
    if (state.auto) state.memoryShown = true;
    guide();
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
    if (auto) state.auto = true; else { state.jumped = true; step(3); }
    guide();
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
      if (it) { it.classList.add("sel", "new"); setTimeout(() => it.classList.remove("sel"), 1400); }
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
      guide();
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
    Object.assign(state, { saves: [], recents: [], invoice: 2041, where: "Documents", jumped: false, auto: false, memoryShown: false });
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
    if (n >= 3) { f1o.classList.add("hover"); moveCursor($("#f1"), 0.47, 0.52); }
    if (n >= 4) { f1o.classList.remove("hover"); jump("Documents/Invoices"); moveCursor($("#f1"), 0.47, 0.52, n === 4); }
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
  new ResizeObserver(() => requestAnimationFrame(guide)).observe(wrap);
  onScroll();
  if (reduced) $$(".reveal").forEach((el) => el.classList.add("in"));

  // Film mode (?film=0…6): only the pretend Mac at one scene, for the README GIF (scripts/make-demo-gif.sh).
  const film = new URLSearchParams(location.search).get("film");
  if (film !== null) {
    document.documentElement.classList.add("film");
    $$(".reveal").forEach((el) => el.classList.add("in"));
    touchMode = false;
    fit();
    setScene(+film);
    screen.style.setProperty("--tx", 0);
    screen.style.setProperty("--ty", 0);
  }
})();
