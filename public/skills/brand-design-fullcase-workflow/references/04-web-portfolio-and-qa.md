# Reference 04 · Interactive Web Portfolio Architecture, Native Site Integration & QA Gate

Use this reference during **Stage 6 & Stage 7** to build responsive interactive brand case studies, integrate natively into existing portfolio websites, and pass live browser QA.

---

## 1. Category-Adaptive Interactive Web Widgets
Every brand web portfolio should feel alive and purposeful—never static screenshots dumped down a page. Pair the **3 Universal Interactive Modules** with **1–2 Category-Specific Modules**:

- **Universal Interactive Modules (Every Brand)**:
  1. **Animated Vector Brand Mark & Wordmark**: Subtle, brand-appropriate SVG motion (pulse sweep, breathing LED, rotating star/seal, or shimmer), always honoring `@media (prefers-reduced-motion: reduce)`.
  2. **Interactive Logo Lab**: Switch across all 4 official colorways (`Primary / Dark / 100%K Mono / Accent`) + toggle live `1X` construction grid & clearspace boundary.
  3. **Click-to-Copy Chromatic Swatches & Fullscreen Cinema Lightbox**: Click any color swatch to copy HEX with toast feedback; click any dieline, product render, mockup, or social poster to open fullscreen zoom (`原尺寸放大` + `←`/`→` keyboard stepping + `Esc` close).

- **Category-Specific Interactive Modules**:
  - **3C Tech**: CMF Finish / Lighting Mode Switcher + Exploded Spec Callout Tabs.
  - **F&B / Restaurant / CPG / Beauty**: Interactive Menu / SKU / Flavor Selector switching packaging render, tasting/dish notes, and accent color live.
  - **Fashion / Lifestyle**: Capsule Lookbook Switcher + Interactive Label/Trim & Textile Pattern Inspector.
  - **Outdoor & Sports / Athletic**: Terrain & Environment Mode Switcher (`Urban Commute` / `Alpine Trail` / `Night Run Reflective`) switching reflective logo mode, colorway, and technical performance icon telemetry (`20,000mm`, `UPF 50+`, `185g`).
  - **Digital / SaaS**: Live Light/Dark Semantic Token Switcher + App Icon Legibility Scale Preview (`20px → 128px`).
  - **Original IP / Collectibles**: Interactive 6-Character Console (`3D 场景 / 3D 白底 / 2D 原画` + live morphing Super Symbol) + Multi-Season Blind Box Vault.
  - **Space / Exhibition**: Interactive Spatial Zone & Wayfinding Switcher + Blueprint↔Reality Toggle.

---

## 2. Deployment Mode A vs. Mode B

### Mode A · Portable Dual-Mode Standalone Package (Cross-Machine Ready)
- **React + Vite + TypeScript + Tailwind v4 (`src/`)**: Configure `base: './'` in `vite.config.ts` so `dist/` deploys cleanly to root or any subpath.
- **Zero-Build Static Mirror (`public/standalone.html`)**: 100% feature-synced single-file HTML sharing `./assets/*` so the site runs even on machines without Node.js. Never name it `public/index.html` inside a Vite repo (avoids build collision with root `index.html`).

### Mode B · Native Integration into an Existing Portfolio Website (e.g., `ye-youlin-portfolio`)
1. **Audit Host Site Visually & Structurally First**:
   - Inspect the live website in the browser and read its repo before editing (`index.html`, config/manifest files, 3D canvas/card stack code, CSS tokens, entry/loader sequence, and `.github/workflows` CI jobs).
   - Update ALL dynamic/static counters (`N COLLECTIONS / M VISUALS`, entry preloader steps, category filter chips, 3D card corner labels, and fallback views).
2. **Speak the Host Site's Native UI Language**:
   - Scope all new CSS cleanly under a dedicated root class (e.g., `.brand-case` / `.ip-case`) matching the host's canvas background, ink/muted text hierarchy, hairline borders, glass pills, segmented toggles, and breakpoints.
   - Plug directly into the host's **native toast notification** (`announce(...)`) and **native fullscreen `<dialog>` lightbox** (extending lightbox stepping to custom galleries while preserving `Esc`, `←`/`→`, and `原尺寸放大`).
   - Support non-WebP stage previews cleanly (`art.stage || 'assets/stage/' + art.id + '.webp'`) so new works render smoothly on WebGL 3D exhibition cards without requiring external image encoders.
3. **Preserve / Align Entry & Loading Sequence**:
   - Never leave duplicate loaders (e.g., an opening preloader *plus* an old `.stack-loader`). If the user wants `Home Entry → Click → Works Loader → Works Stage`, initialize on `ready`, trigger the unified loader on click synced to real asset progress (`window.stackLoadProgress`), and strip the legacy loader cleanly.

---

## 3. 7 Hard-Won Visual & CSS Pitfalls (Always Check!)
1. **Global `svg` Sizing Rules**: Host stylesheets often set global `svg { width: 20px; height: 20px; }` for UI icons, crushing custom vector wordmarks/logos to tiny slivers. Always add `.brand-case svg { width: auto; height: auto; display: block; }` AND explicit inline `style="width:...px;height:...px"` on brand SVGs.
2. **White-Background Assets on Dark Viewports**: When displaying white-background 2D linework or pure-white 3D renders inside a dark console, switch the viewport container to clean studio white (`#ffffff`) so artwork blends seamlessly with zero pasted-sticker seam.
3. **Floating Zoom Badge Overlapping Caption Bars**: Wrap `<img>` and `.zoom-badge` inside a dedicated `position: relative; overflow: hidden;` media container *separate from* `.caption-bar`, so hover badges stay inside the photo corner.
4. **Sticky Header Anchor Occlusion**: Add `scroll-margin-top` matching the fixed header height on every anchored `<section>`.
5. **Empty Lightbox `src=""`**: Initialize closed vanilla HTML modal `<img>` with a 1×1 transparent SVG data URI instead of `src=""`.
6. **Section Numeral Alignment**: Ensure large display numbers (`01`–`09`) match their chapter labels (`CH.01`–`CH.09`) and navigation indices.
7. **Subtle Hardware Glow Proportions**: Keep animated LED/accent halo animations restrained (`scale(1 → 1.42)`, `opacity: 0.20 → 0.55`) for crisp hardware polish.

---

## 4. Mandatory Live Browser QA Gate & Safe Git Deploy
Start the local server via `scripts/serve-local.ps1` (`Cache-Control: no-store`), then verify in a real browser:
- [ ] **Zero Errors**: `0` console errors and `0` HTTP 4xx/5xx requests.
- [ ] **All Visuals Loaded**: Every image across all tabs/seasons/SKUs decodes cleanly (wait ~500ms after dynamic tab switches before screenshotting).
- [ ] **Interactive Flow**: Category filter → card/catalog navigation → every interactive toggle/tab/swatch copy toast → fullscreen lightbox open/step/zoom/close → back navigation.
- [ ] **Mobile (`390×844`)**: `0` horizontal overflow (`scrollWidth <= innerWidth`) and clean responsive stacking.
- [ ] **Manual Screenshot Review**: Visually inspect captured screenshots before presenting preview to the user.
- [ ] **Preview-First Deploy**: Present local preview URL (`http://localhost:PORT/`) + stage screenshots. Only after user confirms, run:
  ```powershell
  git add <intended-files>
  git commit -m "<clear-message>"
  git pull --rebase origin main   # absorbs any GitHub Actions auto-synced PDF/JPG commits
  git push origin main
  ```
  Then terminate the temporary local preview server.
