# FolderHop site — moodboard (5 directions)

**Decision (2026-12-05): direction 4, Pastel, is the site's design** (`site/theme.css`). The four others were removed; they stay described below for reference.

One shared structure (hero, guided demo, bento of feature cards, privacy, download, footer wordmark);
five themes that change type, colour, surfaces and motion. The pretend Mac stays a real-looking Mac in all of them.

Rules every direction must pass (self-review checklist):
- No blurred colour blobs behind text, no outer glow on every element.
- One accent colour, used for actions and FolderHop's own UI only.
- Text contrast ≥ 4.5:1; headings short enough to fit in 2 lines on desktop (FR included).
- Every interactive element has a hover and a press state; motion ≤ 600 ms, eased, disabled with reduced motion.
- Cards: hairline border + at most one soft shadow. Radius consistent per theme.

## 1. Crème (current direction, refined) — "Apple editorial"
- References: apple.com product pages (single background, serif-free but generous), Things 3 site, Resend (large serif display).
- Background #f4efe4, paper cards #fbf8f2, ink #1d1b16, accent macOS blue.
- Type: New York (ui-serif) display, SF text. Pill nav with hairline border.
- Validation: calm, premium, readable; cards add the missing structure of v1.

## 2. Tech — "Graphite"
- References: linear.app (near-black, product shown right under a 2-line hero), resend.com (near-black + crisp type), vercel.com (hairline grids), raycast.com (keycaps).
- Background #121316 (soft black, not grey), cards #17181c, borders rgba(255,255,255,.08) with a 1 px top highlight.
- "Neon" done right: no outer glow. A thin accent border that travels around a card on hover (conic gradient masked to the 1 px border), and the accent on keycaps / active steps only.
- Type: SF display tight tracking, SF Mono for labels and kbd. Faint 64 px grid on the hero only.
- Validation: reads as a serious dev tool; the only light comes from borders, not halos.

## 3. Suisse — "Grid"
- References: International Typographic Style posters, Vitsœ, Teenage Engineering, Rigor & Co (cream + crimson accent).
- Background #f2f1ec, ink #111, accent signal red #e4321b. Zero radius, hairline rules, numbered sections (01, 02…).
- Type: Helvetica Neue bold, huge flush-left headline, small uppercase labels.
- Validation: strong identity, totally different from 1 and 2, very fast.

## 4. Pastel — "Soft"
- References: arc.net, Things 3, Craft — friendly, rounded, colourful but clean.
- A full-page vertical gradient (peach to lilac to sky) that changes as you scroll — allowed: one page-wide gradient, no blobs.
- Type: SF Pro Rounded (ui-rounded) heavy headings, white rounded cards, big radius, playful hover tilts.
- Validation: approachable for non-technical Mac users.

## 5. Rétro Mac — "System 7"
- References: classic Mac OS (System 7 / Mac OS 8 platinum), Panic / Playdate site, Poolsuite FM.
- Light grey #dedede desktop, 1-bit black borders, hard 2 px offset shadows, striped title bars, monospace labels.
- Validation: nostalgic and fun, still legible and modern in spacing; the demo Mac contrasts as "today's Mac".
