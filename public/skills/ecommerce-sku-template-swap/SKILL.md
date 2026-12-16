---
name: ecommerce-sku-template-swap
description: >-
  Universal e-commerce SKU image template replacement workflow powered by Google Flow
  Nano Banana 3 (gflow MCP, model="nano3"). Use this skill whenever the user wants to
  batch-replace products or SKU colorways/variants inside existing rendering/scene images
  (产品SKU套版、电商换色换款套版、渲染图替换产品图) while keeping the scene, framing,
  foreground occluders, and aspect ratio strictly unchanged, verifying the first image
  before batch generation.
---

# E-Commerce SKU Template Swap (Universal)

Automates high-fidelity SKU product swapping across **any e-commerce category** (3C electronics, beauty/skincare, apparel/bags/footwear, home/appliances, F&B packaging, jewelry, collectibles, etc.) using **Google Flow Nano Banana 3 (`nano3`)** via the `gflow` MCP server.

Users only need to place the **base render image(s)** and **replacement SKU product image(s)** in the same folder (or in grouped subfolders). The agent autonomously inspects the images, extracts product & scene visual DNA, validates the first output with a 100% local crop audit, waits for user confirmation, and then batch-generates all remaining SKU images matching the original aspect ratio.

---

## Core Constraints & Acceptance Criteria

Every delivered image MUST satisfy ALL four criteria:
1. **Aspect Ratio Match**: Output aspect ratio matches the original base render (`|output_ratio - base_ratio| / base_ratio <= 2%`).
2. **Strict Scene Lock**: ONLY the target product (and its natural contact shadow/reflection) changes. Background props, framing, camera angle, lighting beams, and any foreground occluders (e.g., human hands, model, straps, props) remain unchanged.
3. **High Product Fidelity**: Colorway/gradient, geometry/silhouette, surface finish, brand logos/labels/print placement, and **self-emitting light effects** (LED backlights, indicator dots, screens) strictly match the replacement product image.
4. **Zero Deformation & Zero Bleed-Through**: No warped edges, stretched proportions, garbled text, duplicate markings inherited from the old product, or remnants of the old product's silhouette.

---

## Step-by-Step Workflow

### Phase 0: Google Flow Preflight (Mandatory)

1. Call `gflow_auth_status` (MCP server `gflow`) before doing paid/quota generation.
   - If authentication is expired or `google_session_only`, **STOP** and instruct the user to run `gflow auth login --browser chrome` (or `gflow auth login --profile <profile> --browser chrome`) in their local terminal.
   - **Never** fall back to the built-in `image-generator` subagent unless the user explicitly approves a fallback.
2. Determine the target Flow `project` ID:
   - If the user provided a Flow project URL/ID (`https://flow.google.com/project/<uuid>`), use that UUID.
   - Otherwise call `gflow_list_projects` and use the user's active existing Flow project.
3. Always use `model: "nano3"` (Nano Banana 3) unless the user explicitly specifies another Flow model.

---

### Phase 1: Same-Folder Scan, Preprocess & Autonomous Visual Analysis

1. Run the preprocessing helper script [prepare_sku_inputs.ps1](./scripts/prepare_sku_inputs.ps1) against the user's input folder and a scratch work directory (e.g., `<Artifact Directory Path>\scratch\sku_refs`):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<SKILL_DIR>\scripts\prepare_sku_inputs.ps1" -InputDir "<USER_FOLDER>" -WorkDir "<SCRATCH_WORK_DIR>"
   ```
   This script automatically:
   - Supports **both** single-folder layouts (1 base render + 1 or N replacement SKU images in the same folder) **and** multi-subfolder batch layouts (e.g., `1/`, `2/`, `3/`).
   - Reads exact `width × height`, computes `ratio`, and selects the closest Google Flow `matched_aspect` (`1:1`, `3:4`, `4:3`, `9:16`, `16:9`, `2:3`, `3:2`, `4:5`, `5:4`, `21:9`, etc.).
   - Converts RGBA transparent PNGs onto a clean pure-white RGB background and saves upload-safe high-quality JPEGs (`q=95`, typically < 5 MB) to prevent >20 MB upload errors and alpha-channel black-background artifacts.
2. **Role Resolution (Same-Folder Support)**:
   - If `unknowns` is non-empty (filenames have no obvious `原渲染图`/`base`/`render` vs `替换`/`sku`/`product` keywords), inspect the images via `read_file` to distinguish the **scene/base render** from the **replacement SKU product image(s)**.
   - If a folder has 1 base render and N SKU product images, create N `(base, product_i)` swap pairs. If role assignment is genuinely ambiguous even after visual inspection, ask the user once to confirm which file is the base render.
3. **Autonomous Product & Scene DNA Analysis**:
   - Read BOTH the base render and the replacement product image for the pilot pair via `read_file`.
   - Load [prompt-and-qa-playbook.md](./references/prompt-and-qa-playbook.md) and extract:
     - **Base Render Scene Lock** (framing, camera angle, background props, light direction, foreground occluders like hands/props, legacy product traits to eradicate).
     - **Replacement Product Visual DNA** (silhouette, exact colorway/gradient, material finish, **active lighting/LED backlight/indicators**, brand logos/labels, and exact print placement rules such as side-printed vs top-printed).

---

### Phase 2: Pilot First-Image Generation & 100% Crop Self-Audit

**NEVER run the full batch before the user approves the first pilot image.**

1. Construct a tightly structured prompt following the 5-block blueprint in [prompt-and-qa-playbook.md](./references/prompt-and-qa-playbook.md).
2. Call `gflow_generate_image` for **Pair 1 only**:
   - `model`: `"nano3"`
   - `aspect`: `<base.matched_aspect>`
   - `count`: `1`
   - `project`: `<FLOW_PROJECT_ID>`
   - `out_file`: relative filename (e.g., `"sku_swap_pilot_v1.png"`)
   - `reference_images`: `[base.upload_path, product.upload_path]`
   - `wait`: `true`
3. Run [audit_sku_output.ps1](./scripts/audit_sku_output.ps1) on the generated file:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<SKILL_DIR>\scripts\audit_sku_output.ps1" -BaseRenderPath "<BASE_SRC>" -OutputImagePath "<GFLOW_OUT>" -CropOutPath "<SCRATCH_CROP_PNG>" -CopyToPath "<DELIVERY_PATH>"
   ```
   *(Adjust `-CropBox "x,y,w,h"` if the product is not centered in the frame.)*
4. **Mandatory Dual Visual QA**:
   - Call `read_file` on **BOTH** the full generated image **AND** the 100% zoomed `<SCRATCH_CROP_PNG>`.
   - Audit every acceptance criterion strictly:
     - Ratio deviation `<= 2%`?
     - Background & foreground occluders completely intact?
     - Product geometry, colors, materials, **backlight/glow**, logos, and text accurate with zero deformation or duplicate/ghost markings?
   - **Auto-Repair Loop**: If ANY clear defect appears in the 100% crop (missing backlight, duplicate markings, garbled brand/text, hybrid old+new geometry, warped occluder, ratio drift), diagnose using the Failure Matrix in [prompt-and-qa-playbook.md](./references/prompt-and-qa-playbook.md), refine the prompt with explicit corrective rules, and regenerate (up to 2 auto-retries) **before** presenting to the user. Remove failed intermediate copies from the user's delivery folder so only clean results remain.
5. **Mandatory User Confirmation Gate**:
   - Present the pilot result with clickable links to the output image and 100% crop, plus a concise QA table (dimensions, aspect ratio diff, scene lock, product fidelity, detail notes).
   - **STOP and wait for user approval** (or incorporate user adjustments and re-verify pilot) before proceeding to Phase 3.

---

### Phase 3: Batch Execution & Final Acceptance Report

Once the user confirms the pilot image:

1. Lock the approved prompt structure, lighting/backlight calibration, and user preferences.
2. For each remaining `(base, product)` pair:
   - Read the pair's base/product images via `read_file` if they differ from the pilot (e.g., different angle, different occluders, different SKU color/material) and update the Product & Scene DNA blocks accordingly.
   - Generate via `gflow_generate_image(model="nano3", aspect=<base.matched_aspect>, count=1, reference_images=[base.upload_path, product.upload_path], ...)`.
   - Run [audit_sku_output.ps1](./scripts/audit_sku_output.ps1) + dual visual QA (full image + 100% crop). Auto-repair up to 2 times if a defect is detected.
   - Save the passing output into the corresponding input folder using clean, collision-free naming:
     - Single base + multiple SKUs: `<BaseName>_套版_<ProductName>.jpg` (e.g., `原渲染图_套版_樱花粉.jpg`)
     - Subfolder 1-to-1 pair: `套版结果_<ProductName>.jpg` (or `套版结果.jpg`)
3. Deliver a concise **Batch Verification Summary Table** listing every pair's source files, output file link, resolution & aspect ratio comparison, and pass/fail audit status.
