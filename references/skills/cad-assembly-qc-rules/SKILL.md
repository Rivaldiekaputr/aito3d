---
name: cad-assembly-qc-rules
description: >-
  Quality control (QC), anti-collision, anti-floating, coaxial/centerline alignment,
  curved-vessel nozzle embedding, parametric safety, GMP pharma dosing layout, and
  SolidWorks RAM/performance rules learned from real multi-assembly CAD sessions.
  Use this skill BEFORE finalizing any large or complex CAD part, sub-assembly, or
  master assembly in SolidWorks to review, catch clashes, misalignments, or floating
  parts, generate QC reports, and prevent SolidWorks hangs.
---

# CAD Assembly QC & Error-Prevention Rules

Apply these rules whenever designing, modifying, or reviewing large or complex SolidWorks parts, sub-assemblies, or industrial/pharmaceutical skids. Every rule comes directly from real defects caught in production CAD sessions.

## 1. Mandatory QC Gate (Review Before Declaring Done)

For any design with **5+ parts** or **2+ sub-assemblies**, **always** execute **all 5** formal QC checks before telling the user the work is complete:

1. **Interference Check:** Run `asm_interference` / `check_interference` on each sub-assembly and on the master assembly. Separate:
   - *Expected thread engagement / intentional weld-embed* (e.g., bolt major Ø overlapping tap-drill minor Ø, or nozzle neck entering an uncut dome) — note exact volume & verify it is intentional.
   - *Real structural clashes* (any solid-on-solid overlap between frames, vessels, shafts, blades, gates, bellows, brackets, cabinets, or fasteners hitting non-mating parts) — **MUST be `FAIL` (`0.000 mm³` required)**.
2. **Coaxial / Centerline Alignment Check (CRITICAL — Interference Alone Misses This!):**
   - `asm_interference == 0` **DOES NOT** detect off-center misalignment when a smaller flange sits flat on a larger flange (e.g., a `Ø152` bellows sitting `20 mm` off-center on a `Ø210` inlet flange reports `0.000 mm³` clash!).
   - For **every mating stack** (nozzle ↔ bellows ↔ gate ↔ hopper, vessel nozzle ↔ homogenizer/agitator, drain nozzle ↔ valve, column ↔ bracket, shaft ↔ bearing), compare exact assembly coordinates numerically:
     - **Coaxial tolerance:** `|ΔX| ≤ 0.1 mm` and `|ΔZ| ≤ 0.1 mm` (for Y-up vertical stacks; adjust axes for horizontal shafts).
     - **Flush-contact tolerance:** `|top_Y_lower − bottom_Y_upper| ≤ 0.1 mm` (zero unintentional gap AND zero plunge).
   - Print these exact deltas in the QC summary table.
3. **Support / Anti-Floating Check:** Confirm every single component's bounding box physically rests on, hangs from, bolts to, or mates with a real supporting structure (floor `Y = 0`, beam, column, bracket, load-cell hanger, flange, saddle foot, shaft shoulder).
4. **Curved-Surface / Dome Embedding Check (Pressure/Pharma Vessels):**
   - For vertical nozzles mounted on an ellipsoidal or torispherical head ($a$ = outer dome radius, $b$ = head height, $y_{\text{tan}}$ = tangent line height):
     $$y_{\text{dome}}(r) = y_{\text{tan}} + b\sqrt{1 - (r/a)^2}$$
   - Verify **all 360°** of the nozzle neck stays inside the dome: `r_center + r_neck_outer < a` (e.g., `245 + 80 = 325 < 328 mm`), **AND** `nozzle_bottom_Y < y_dome(r_center + r_neck_outer)` so no portion ever hangs in open air above the main flange.
   - Check bolt-circle clearance: `r_center + r_flange_outer` vs main flange bolt heads (`BCD/2 − r_bolt_head`).
5. **Multi-View + Junction Close-Up Visual Inspection:**
   - Capture `iso`, `front`, `right` (and `back` / `top`).
   - **Never rely on full-assembly `zoomToFit` alone:** on a `3+ m` tall skid rendered at `960–1280 px`, a **`20 mm` offset is only ~4–5 pixels** and easily escapes visual review.
   - Always inspect **close-up or section views** (or check exact numeric deltas from step 2) at dense junctions: **bellows ↔ inlet flange**, **manhole ↔ dome**, **motor/homogenizer ↔ center port**, **load-cell hanger ↔ hopper rim**, **cabinet ↔ column bracket**, **drain ↔ valve**.
6. **Parametric Rebuild Health:** After any `dimension_set` / `set_dimension` edit, verify `rebuilt == true` and `errors == []`.

### Required QC Report / Failure Table Format

If **any** check fails, do **NOT** claim completion. Output a concise report covering:

```markdown
| Component / Pair | Check / Defect Type | Measured Value (mm / mm³) | Root Cause | Required Fix |
| :--- | :--- | :--- | :--- | :--- |
| `<part A> <-> <part B>` | Clash / Misalign / Floating / Dome / Process | `ΔX=..., ΔY=..., ΔZ=..., vol=...` | `<why it happened>` | `<exact coordinate / design change>` |
```

## 2. Anti-Floating Rules (Every Part Must Be Supported)

- **Floor-standing parts** (base plates, vessel legs, frame columns): `min Y` (in Y-up) must sit exactly at `Y = 0.0 mm`.
- **Overhead equipment** (auger feeders, weigh hoppers, motors): verify **actual structural beams/cross-beams** sit directly beneath every saddle foot or mounting bracket.
  - *Lesson:* Placing screw auger feeders at `Y = 2555` above an open perimeter frame leaves saddle feet floating. Always place cross-beams directly beneath saddle footprints while keeping the discharge drop zone above the hopper mouth completely open.
- **Weigh hoppers / suspended instruments:** model real **load-cell hangers** (`Y_beam_bottom` down flush to `Y_hopper_rim`) rather than leaving the hopper floating below the frame.
- **Wall/column-mounted enclosures** (control cabinets, HMI boxes): verify real **mounting brackets / hollow collars** physically tie the enclosure to the structural column with zero clash (`0.000 mm³`) and flush side contact.

## 3. Anti-Collision & Clearance Rules

- **Verify Drawing Dimensions Against Physics:** Source 2D drawings (even competition sheets) can contain impossible overlaps.
  - *Lesson:* On an adjustable bearing sheet, post pitch `90 mm` caused `Ø20` holes to cut into the `Ø80` cylinder wall, and `M12` clamp bolt pitch `130 mm` physically sliced into the `Ø20` post at `±65 mm`. Always check wall ligament (`>= 3–5 mm` between adjacent holes) and **hex-head / wrench clearance** before accepting drawing pitches.
- **Fastener Depth vs Wall Thickness:** Check bolt/set-screw length against wall thickness so tips do not accidentally pierce internal bushings, shells, or rotating parts.
- **Hub / Blade Shaft Bores:** Always cut the matching central shaft bore through combined rotor/hub parts so shaft insertion produces `0.000 mm³` interference.
- **Adjacent Top-of-Tank Equipment:** Check both **radial clearance** and **vertical flange clearance** (e.g., a manhole flange passing cleanly beneath an elevated center-nozzle flange with `>= 20 mm` daylight gap).
- **Bounding-Box & Origin Verification After Every Transform:** Never assume `insert_component` uses origin (in Python MCPs it uses bbox center; in `soheil-mp` `asm_insert` uses part origin — always read back the returned `originMm` and `box`!).

## 4. Pharmaceutical / Process Layout Rules

- **Independent Powder Dosing (No Series Sharing):** Never route multiple dispensing tanks (`DT-101..104`) through a single shared screw auger (causes cross-contamination and breaks independent recipe weighing). Always design **1 Dispensing Tank → 1 Dedicated Screw Auger → 1 Dedicated Drive Motor** discharging independently into the weigh hopper.
- **Sanitary Discharge Valve:** Include the bottom discharge valve (e.g., `XV-106`) beneath the vessel drain nozzle and verify floor clearance (`>= 200 mm` for sanitary discharge hose/manifold).
- **Service & Cleanability Gaps:** Keep adequate clearance between parallel dispensing tanks/motors (`>= 40–50 mm` for maintenance access) and internal sanitary offsets (`15 mm` baffle-to-wall standoff for CIP).
- **Motor Orientation:** Prefer coaxial inline mounting at the rear of each auger barrel unless space explicitly requires an angled/right-angle drive, keeping all motor bodies clear of adjacent tanks and frame beams.

## 5. Parametric Zero-Thickness Prevention

- Whenever moving holes, slots, or bosses parametrically, check whether an edge becomes **exact-tangent (`0.000 mm`)** to a neighboring recess, fillet, or pocket.
  - *Lesson:* Shifting `Ø16` holes from `±45` to `±55` made their inner edge (`±47`) exactly tangent to a `94 mm` bottom recess (`±47`), triggering SolidWorks rebuild error 51. Keep `>= 2 mm` margin or resize the recess immediately.

## 6. SolidWorks RAM, GPU & Stability Protocol

- **Keep Open Document Count Low:** Never keep 20+ parts/assemblies open simultaneously. Save and close each part/sub-assembly (`doc_close`) before starting the next; open the Master Assembly only at the final integration step.
- **Use Small Tool Batches:** Keep SolidWorks MCP batches small (**2–4 calls per turn**) during heavy assembly work to prevent COM STA queue stalls and Windows RAM paging freezes.
- **GPU Reality Check:** RTX VRAM accelerates viewport rendering/shadows/RealView **only**. It **cannot** absorb System RAM used by B-Rep geometry, feature rebuilds, or open documents. Turn off RealView/Shadows and *Enhanced graphics performance* during heavy automated builds.
- **Backup Before Upgrading SW Versions:** Files saved in a newer SolidWorks release (e.g. SW 2024) cannot be reopened in an older release (SW 2022) except via STEP. Back up project folders before migrating.
- **Server Restart & COM Attach:** On `soheil-mp-solidworks-mcp` (`v0.1.0`), if an Antigravity restart leaves an older `SLDWORKS.exe` unreachable via `GetActiveObject`, terminate `SLDWORKS.exe` (`Stop-Process -Name SLDWORKS -Force`) and reconnect via `sw_connect(launch=true)`.
