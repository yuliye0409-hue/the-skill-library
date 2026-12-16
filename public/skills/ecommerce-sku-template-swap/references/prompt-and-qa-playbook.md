# E-Commerce SKU Template Swap — Prompt & QA Playbook

Use this reference when constructing prompts for `gflow_generate_image(model="nano3")` and when auditing or auto-repairing generated images across any e-commerce category.

---

## 1. Universal Product & Scene DNA Extraction Checklist

Before writing a single word of the prompt, inspect BOTH **Image 1 (base render)** and **Image 2 (replacement SKU product)** via `read_file` and note:

### A. Image 1 — Base Render Scene Lock
1. **Framing & Camera**: Exact aspect ratio (`matched_aspect`), camera angle (top-down, 3/4 isometric, eye-level, macro, lifestyle), focal length/DOF.
2. **Environment & Props**: List every key surrounding prop, surface texture (wood grain, marble, leather mat, studio sweep, fabric backdrop), light direction, sunlight streaks, reflections, and cast shadows that MUST stay pixel-identical.
3. **Foreground Occluders (CRITICAL)**: Check if ANYTHING overlaps the product in Image 1:
   - Human hands, fingers, wrists, arms, face, hair, clothing
   - Foreground props (leaves, water droplets, packaging flaps, straps, utensils, cables, glasses)
   - If occluders exist, explicitly lock them **ON TOP OF** the replaced product with natural contact shadows.
4. **Legacy Product Traits to Eradicate**: Identify distinctive features of the *old* product in Image 1 that might bleed into the replacement (e.g., round shapes vs square shapes, top-printed text vs side-printed text, glossy vs matte, old color tint, old handle/cap shape).

### B. Image 2 — Replacement SKU Visual DNA (Category-Agnostic)
Inspect Image 2 carefully and capture ALL distinguishing attributes:
1. **Silhouette & Rigid Geometry**: Exact proportions, edge crispness, curves, aspect ratio, bezels, handles, spouts, buttons, buckles, seams, straps, or modular layout.
2. **Colorway & Surface Finish**: Exact hue(s), ombre/gradient direction, color blocking, matte vs glossy vs satin vs frosted glass vs brushed metal vs fabric weave vs leather grain.
3. **Self-Emitting / Active Lighting Effects (DO NOT MISS!)**:
   - LED backlights (e.g., keyboard under-keycap glow, gaming mouse RGB strip, smart speaker light ring)
   - Indicator LEDs (power/status dots, charging LEDs)
   - Illuminated displays / OLED screens / reflective metallic rims
   - *Rule*: Explicitly instruct Nano Banana 3 to preserve and render these active light sources naturally within the scene's ambient lighting — NEVER let scene shadow blending extinguish product backlighting!
4. **Markings, Logos, Prints & Placement Exclusivity**:
   - Exact brand wordmark/logo spelling, placement, color, and finish (printed, debossed, metallic).
   - Print placement rule: e.g., if a product has **side-printed-only** labels/keycaps, or a **blank front / logo-only-on-cap**, explicitly state where markings appear AND explicitly forbid duplicate markings inherited from Image 1.
   - For cosmetics/food/packaging: lock exact bottle label layout, typography hierarchy, cap color, and liquid tint/transparency.
   - For apparel/bags/footwear: lock exact fabric weave, stitching color, hardware finish (gold/silver/gunmetal zipper & clasp), sole tread, and pattern scale.

---

## 2. Universal Prompt Blueprint (`nano3`)

Assemble every prompt using this 5-block structure (adapt specifics from your visual inspection):

```text
Edit Image 1 by replacing ONLY the <exact description of old product in Image 1> with the exact <concise description of replacement product in Image 2> shown in Image 2.

1. SCENE & CAMERA LOCK: Keep EVERYTHING else in Image 1 completely identical and unchanged: exact <aspect> framing, camera angle, focal length, <enumerate key background surfaces, props, lighting beams, and ambient shadows>.

2. FOREGROUND OCCLUSION LOCK (include whenever occluders exist): Keep <hands/fingers/model/foreground props> completely intact in their exact original pose, position, and contours resting naturally ON TOP OF the replaced product, casting realistic soft contact shadows onto the product without warping fingers, props, or product surfaces.

3. FAITHFUL PRODUCT DNA FROM IMAGE 2 (ZERO DEFORMATION): Place the product from Image 2 in the exact same position, scale, footprint, and perspective as the original product in Image 1. Faithfully reproduce every detail from Image 2:
- Geometry & Structure: <exact silhouette, straight/curved edges, components, zero remnants of old product shape>.
- Colorway & Material: <exact colors, gradients, textures, finishes>.
- Active Lighting / Backlight / Glow (if present in Image 2): <explicitly describe glow color, intensity, emission gaps, indicator LEDs — do NOT darken or extinguish>.
- Branding, Labels & Print Placement: <exact logo spelling, label/legend locations, and explicit anti-duplication rule if placement differs from Image 1>.

4. NATURAL INTEGRATION: Match Image 1's ambient lighting direction, specular reflections, and realistic contact shadows on the supporting surface so the replaced product looks like an authentic, unedited commercial photograph with zero warping or distortion.
```

---

## 3. Common Failure Modes & Auto-Repair Rules

When auditing the **full image + 100% product crop**, check for these exact defects and apply the targeted fix on retry (max 2 auto-retries before escalating to the user):

| Defect Observed in 100% Crop | Root Cause | Targeted Auto-Repair Addition |
| --- | --- | --- |
| **Missing product backlight / LED glow** | Scene shadow blending darkened gaps/LEDs | Add explicit `(RESTORE PRODUCT BACKLIGHTING EXACTLY AS IN IMAGE 2: bright luminous <color> glow visible in <locations>; do NOT leave dark unlit gaps)` |
| **Duplicate legends / ghost markings from Image 1** (e.g. top + side printing) | Base render's print placement bled through | Explicitly forbid legacy placement: `The <top/front> surface must be 100% BLANK smooth solid color; markings appear ONCE ONLY on <exact location from Image 2> — NEVER duplicate.` |
| **Tiny typos / garbled brand logo or text** | Insufficient text anchoring | Spell out the exact critical text strings verbatim in the prompt (`<BRAND>`, key labels) and state `crisp, accurately spelled`. |
| **Hybrid old+new silhouette** (e.g. half-round/half-square, old cap shape) | Model stayed too close to Image 1's mask | Explicitly negate the old geometry: `zero <old shape feature> remaining anywhere`. |
| **Warped/melted occluder (fingers/props)** | Product replacement overwrote foreground mask | Strengthen Foreground Lock with exact finger/prop count & contact shadow instruction. |
| **Aspect ratio mismatch (> 2% diff)** | Wrong `aspect` flag passed | Re-check `prepare_sku_inputs.ps1` `matched_aspect` and explicitly include `exact <aspect> framing` in the prompt. |
| **Background prop shifted / re-lit** | Prompt too vague about background lock | Enumerate every major background object from Image 1 in Block 1 (`SCENE & CAMERA LOCK`). |
