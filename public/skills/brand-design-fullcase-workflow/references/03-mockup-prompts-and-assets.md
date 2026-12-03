# Reference 03 · Category-Adaptive Studio Mockup Prompts & Asset Localization

Use this reference during **Stage 4 & Stage 6** to generate coherent studio photography mockups for ANY brand category and localize assets cleanly.

---

## 1. Shared Art Direction Spine (Prevents Inconsistent AI Collage Look)
Before writing individual mockup prompts, lock a single **Art Direction Spine** reused verbatim across all 7 shots:
1. **Identity Lock**: Exact brand name spelling, finalized icon silhouette description, exact HEX/color names, and graphic motif.
2. **Material (CMF) Lock**: Exact tactile finishes (e.g., matte laminated 350g board with spot glossy UV, brushed anodized aluminum, frosted amber glass, 12oz unbleached heavyweight cotton, soft-touch 0.55 matte PVC).
3. **Lighting & Lens Lock**: Consistent architectural studio daylight or moody rim-lit hardware lighting, natural contact shadows, 50mm–85mm commercial product lens, clean uncluttered set design, zero gibberish tiny text.

---

## 2. Adaptive 7-Shot Studio Mockup Matrix
Tailor the 6 touchpoint slots + 1 Unified Family Hero Shot to the active Category Track:

| Slot | 3C Tech / Hardware | F&B / Restaurant / CPG | Fashion / Lifestyle | Outdoor & Sports / Athletic | Digital / SaaS | Original IP / Toy | Space / Exhibition |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **01 Hero Unit** | Hero device + retail box | Hero meal box / bottle + carton | Flagship garment + woven label | Shell jacket / running shoe + tech hangtag | Laptop/phone showing live UI | Single blind box + 85mm figure | Main facade / entrance arch |
| **02 Secondary Merch** | Accessories / cable / case | Gift set / menu & placemat kit | Leather/canvas bag + dust bag | Insulated trail flask + reflective cap | Tablet + adaptive app icon screen | Dual MagSafe phone cases | Hanging wayfinding signage |
| **03 Everyday Carry** | Commute tech pouch / sleeve | Branded takeaway bag + seal | 12oz tote + die-cut hangtags | Ripstop dry-bag / cycling musette | Branded hoodie / tote swag | 12oz commute canvas totes | Souvenir tote + folded map |
| **04 Ritual / Lifestyle** | Desk setup w/ ambient LED | Coffee cup sleeve + apron | Editorial lookbook flatlay | Race bib + topographic sticker pack | Desk coffee cup + sticker pack | Coffee sleeve + die-cut stickers | Event ticket + VIP lanyard |
| **05 Retail / Packaging** | Open box + EVA foam tray | Countertop SKU display tray | Rigid gift box + tissue wrap | Corrugated shoe/gear box + spec card | Welcome kit box + NFC card | 6-pack display box + ID cards | Stamp card + brochure stand |
| **06 Space / Scale** | Flagship 3C experience wall | Restaurant facade / cafe bar | Concept store rack & mirror | Flagship gear wall / trailhead pop-up | Conference booth / LED wall | Pop-up store + giant sculpture | Focal interactive installation |
| **07 Unified Hero (16:9)** | Full hardware & packaging family table shot | Full dining/SKU/takeaway family shot | Full capsule trim + packaging flatlay | Full gear + shoebox + flask + hangtag table shot | Multi-device UI + physical swag family shot | All 6 figures + full merch table shot | Hero wide architectural panorama + collateral |

---

## 3. Local Asset Export, Verification & Natural Dimension Inspection
1. Save all web assets locally inside the project (`public/assets/` for standalone or `assets/work/<brand-slug>/` for integrated sites) using clean kebab-case names (`hero-cover.jpg`, `mockup-01-hero.png` .. `mockup-07-unified-hero.png`, `dieline-primary.png`, `social-01.jpg` .. `social-04.jpg`, plus category-specific assets).
2. Download remote/Figma image exports with retry (`curl.exe --retry 3`) and verify:
   - Total count matches expectation.
   - Zero `0-byte` files exist.
3. Programmatically read exact natural pixel dimensions (`width` × `height`) before populating any portfolio manifest (`artwork.js` / `projectData.ts`) so WebGL 3D cards, aspect-ratio containers, and auto-generated PDFs never crop or stretch visuals:
   ```powershell
   Add-Type -AssemblyName System.Drawing
   Get-ChildItem "<assets-dir>" -File | ForEach-Object {
     $img = [System.Drawing.Image]::FromFile($_.FullName)
     Write-Output "$($_.Name) : $($img.Width)x$($img.Height)"
     $img.Dispose()
   }
   ```
