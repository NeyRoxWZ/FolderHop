/* FolderHop site: i18n, reveals, and a pretend Mac running FolderHop. No dependencies. */
(() => {
  "use strict";
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------------- i18n ---------------- */
  const FR = {
    "family.demo": "Essayez ici.",
    "family.demo.intro": "Suivez les étapes pour essayer le parcours avec des données d’exemple.",
    "family.features": "Quatre façons d’arriver au bon endroit.",
    "family.privacy": "Privé par conception.",
    "family.download": "Téléchargez FolderHop.",
    "family.mac": "Télécharger pour Mac",
    "family.first.title": "Première ouverture",
    "family.first.copy": "Ouvrez le DMG et glissez l’app dans Applications. Si macOS vous demande de confirmer, suivez l’indication dans Réglages Système → Confidentialité et sécurité.",
    "family.brew": "Installer avec Homebrew",
    "family.copy": "Copier",
    "family.faq": "Questions fréquentes.",
    "family.faq0.q": "Quelles apps fonctionnent avec FolderHop ?",
    "family.faq0.a": "FolderHop fonctionne avec les fenêtres Ouvrir et Enregistrer standard. Pour les fenêtres personnalisées, Contrôle-G peut copier le chemin du dossier Finder.",
    "family.faq1.q": "Pourquoi demande-t-il des autorisations ?",
    "family.faq1.a": "L’autorisation Accessibilité détecte la fenêtre ouverte. L’automatisation du Finder récupère son dossier.",
    "family.faq2.q": "Où sont stockés mes favoris ?",
    "family.faq2.a": "Les favoris, dossiers récents et suggestions sont stockés sur votre Mac.",
    "family.skip": "Aller au contenu",
    "family.fact1.title": "Un clic dans le Finder", "family.fact1.copy": "Ouvrez le dossier affiché",
    "family.fact2.title": "Raccourci clavier", "family.fact2.copy": "Appuyez sur Contrôle-G",
    "family.fact3.title": "Mémoire des dossiers", "family.fact3.copy": "Retient où vous enregistrez",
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
  let lang = siteLanguage.value;
  const L = () => T[lang];
  // Folder names shown in the demo
  const NAMES = { fr: { Documents: "Documents", Invoices: "Factures", Clients: "Clients", Desktop: "Bureau", Downloads: "Téléchargements", Pictures: "Images", Notes: "Notes" } };
  const nm = (n) => (lang === "fr" && NAMES.fr[n]) || n;

  function applyLang() {
    document.documentElement.lang = lang;
    $$("[data-i18n]").forEach((el) => { el.textContent = (lang === "fr" ? FR : EN)[el.dataset.i18n] ?? EN[el.dataset.i18n]; });
    if (typeof render === "function") { render(); guide(); }
  }
  siteLanguage.onChange(() => { lang = siteLanguage.value; applyLang(); });

  /* ---------------- reveal + nav ---------------- */
  const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } }), { rootMargin: "0px 0px -8% 0px" });
  $$(".reveal").forEach((el) => {
    const sibs = [...el.parentElement.children].filter((c) => c.classList.contains("reveal"));
    el.style.setProperty("--d", `${Math.min(sibs.indexOf(el), 4) * 0.08}s`);
    io.observe(el);
  });
  const onScroll = () => {
    if (touchMode) scrollScene();
  };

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
  /* Dock icons: drawn in the current macOS style (continuous-corner squircle, layered gradients, highlights). */
  const SQ = "M32 3C11.5 3 3 11.5 3 32s8.5 29 29 29 29-8.5 29-29S52.5 3 32 3z";
  const gear = (cx, cy, r1, r2, teeth) => {
    let d = "";
    for (let i = 0; i < teeth * 2; i++) {
      const a0 = (i / (teeth * 2)) * Math.PI * 2, a1 = ((i + 1) / (teeth * 2)) * Math.PI * 2, r = i % 2 ? r1 : r2;
      const p = (a, rr) => `${(cx + Math.cos(a) * rr).toFixed(2)} ${(cy + Math.sin(a) * rr).toFixed(2)}`;
      d += (i ? "L" : "M") + p(a0 + 0.06, r) + "L" + p(a1 - 0.06, r);
    }
    return d + "Z";
  };
  const shine = (id) => `<path d="${SQ}" fill="url(#${id}s)"/><defs><linearGradient id="${id}s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".28"/><stop offset=".45" stop-color="#fff" stop-opacity="0"/></linearGradient></defs>`;
  const DOCK = [
    ["Finder", `<defs><linearGradient id="fiB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3fb9ff"/><stop offset="1" stop-color="#0a63e6"/></linearGradient>
      <linearGradient id="fiW" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fbfdff"/><stop offset="1" stop-color="#d3deeb"/></linearGradient><clipPath id="fiC"><path d="${SQ}"/></clipPath></defs>
      <g clip-path="url(#fiC)"><rect width="64" height="64" fill="url(#fiW)"/>
      <path d="M0 0h35c-3.5 7-5.2 14-5.2 21 0 3.2.4 6.2 1.1 9.1-2.6.2-4.1 1.2-4.1 2.7 0 1.6 1.9 2.6 5.3 2.8.6 9.6 3.4 18.4 8.2 28.4H0z" fill="url(#fiB)"/></g>
      <rect x="18.5" y="19" width="3.6" height="9" rx="1.8" fill="#0f2747"/><rect x="42" y="19" width="3.6" height="9" rx="1.8" fill="#0f2747"/>
      <path d="M15.5 41.5c10.5 8.5 22.5 8.5 33 0" fill="none" stroke="#0f2747" stroke-width="2.6" stroke-linecap="round"/>${shine("fi")}`, true],
    ["Safari", `<defs><linearGradient id="saBg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#e3e6eb"/></linearGradient>
      <radialGradient id="saD" cx=".5" cy=".38" r=".7"><stop offset="0" stop-color="#5fe0ff"/><stop offset=".6" stop-color="#1e8bf5"/><stop offset="1" stop-color="#1159d6"/></radialGradient></defs>
      <path d="${SQ}" fill="url(#saBg)"/><circle cx="32" cy="32" r="23" fill="url(#saD)"/>
      <circle cx="32" cy="32" r="20" fill="none" stroke="#fff" stroke-opacity=".9" stroke-width="2.2" stroke-dasharray=".7 2.45"/>
      <path d="M46 18 29.6 29.6l4.8 4.8z" fill="#ff3b30"/><path d="M18 46l11.6-16.4 4.8 4.8z" fill="#f2f2f7"/><circle cx="32" cy="32" r="1.6" fill="#1159d6"/>${shine("sa")}`],
    ["Mail", `<defs><linearGradient id="maB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#58d0ff"/><stop offset="1" stop-color="#1569f0"/></linearGradient>
      <linearGradient id="maE" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#e6eef9"/></linearGradient></defs>
      <path d="${SQ}" fill="url(#maB)"/><rect x="12" y="19" width="40" height="27" rx="3.5" fill="url(#maE)"/>
      <path d="M13.5 21.5 32 35.5l18.5-14" fill="none" stroke="#b4cde9" stroke-width="2.2" stroke-linejoin="round"/>
      <path d="M13.5 44 27 32.5M50.5 44 37 32.5" stroke="#d5e3f3" stroke-width="1.6"/>${shine("ma")}`],
    ["Notes", `<defs><linearGradient id="noY" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe26a"/><stop offset="1" stop-color="#ffc414"/></linearGradient><clipPath id="noC"><path d="${SQ}"/></clipPath></defs>
      <g clip-path="url(#noC)"><rect width="64" height="64" fill="#fbfbf8"/><rect width="64" height="21" fill="url(#noY)"/><rect y="21" width="64" height="1.2" fill="#e8b800"/>
      <path d="M11 32h42M11 40h42M11 48h42" stroke="#dcdcd8" stroke-width="1.4"/>
      <path d="M11 13.5h42" stroke="#fff" stroke-opacity=".55" stroke-width="1.4" stroke-dasharray="1.4 3"/></g>${shine("no")}`],
    ["TextEdit", `<defs><linearGradient id="teB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f7f7f8"/><stop offset="1" stop-color="#d9dade"/></linearGradient>
      <linearGradient id="teP" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5a5a5f"/><stop offset="1" stop-color="#1d1d1f"/></linearGradient></defs>
      <path d="${SQ}" fill="url(#teB)"/><g transform="rotate(-4 32 33)"><rect x="17" y="12" width="30" height="40" rx="2" fill="#fff" stroke="#cfd0d4" stroke-width=".8"/>
      <path d="M22 20h20M22 25h20M22 30h16M22 35h20M22 40h12" stroke="#9a9ba1" stroke-width="1.7" stroke-linecap="round"/></g>
      <path d="M50 14.5 33.5 41l-2.2 5.6 4.6-3.8 16.5-26.5z" fill="url(#teP)"/><path d="M49.6 15.2l2.7 1.7" stroke="#d4af37" stroke-width="3" stroke-linecap="round"/>${shine("te")}`, true],
    ["System Settings", `<defs><linearGradient id="seB" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c9c9ce"/><stop offset="1" stop-color="#8a8a90"/></linearGradient>
      <radialGradient id="seG" cx=".5" cy=".4" r=".6"><stop offset="0" stop-color="#9c9ca2"/><stop offset="1" stop-color="#3c3c41"/></radialGradient></defs>
      <path d="${SQ}" fill="url(#seB)"/><path d="${gear(32, 32, 19, 22.5, 14)}" fill="url(#seG)"/><circle cx="32" cy="32" r="14" fill="#d6d6db"/>
      <path d="${gear(32, 32, 9.5, 12, 8)}" fill="#5b5b61"/><circle cx="32" cy="32" r="4.2" fill="#d6d6db"/>${shine("se")}`],
    "sep",
    ["Trash", `<defs><linearGradient id="trB" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff" stop-opacity=".55"/><stop offset=".5" stop-color="#fff" stop-opacity=".85"/><stop offset="1" stop-color="#fff" stop-opacity=".5"/></linearGradient></defs>
      <path d="M17 17h30l-2.6 39.5a3.5 3.5 0 0 1-3.5 3.2H23.1a3.5 3.5 0 0 1-3.5-3.2z" fill="url(#trB)" stroke="rgba(60,60,67,.45)" stroke-width=".9"/>
      <path d="M24.5 23l1 31M32 23v31M39.5 23l-1 31" stroke="rgba(60,60,67,.28)" stroke-width="1.6" stroke-linecap="round"/>
      <rect x="14.5" y="13.5" width="35" height="5" rx="2.5" fill="#f2f2f5" stroke="rgba(60,60,67,.45)" stroke-width=".9"/>`],
  ];
  $("#dock").innerHTML = DOCK.map((d) => d === "sep" ? '<i class="sep"></i>'
    : `<span class="${d[2] ? "run" : ""}" title="${d[0]}"><svg viewBox="0 0 64 64">${d[1]}</svg></span>`).join("");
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
