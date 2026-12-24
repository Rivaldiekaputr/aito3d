---
name: solidworks-mcp-python-guide
description: >-
  Fast-path cheat sheet and exact tool schemas for SolidworksMCP-python (v2.2.0) running in SOLIDWORKS_MCP_TOOL_MODE=search on SolidWorks 2022 SP5.0. Use this skill BEFORE calling search_tools or call_tool on the solidworks MCP server so you pick only the exact tools needed, avoid redundant searches, avoid schema pitfalls, and work in minimal turns.
---

# SolidworksMCP-python Fast-Path Guide (SW 2022)

This skill eliminates redundant `search_tools` lookups and trial-and-error calls when driving **`SolidworksMCP-python` v2.2.0** in `SOLIDWORKS_MCP_TOOL_MODE=search`.

## 1. Calling Convention (`call_tool`)

Every discovered tool is invoked via `call_tool`:

```json
{
  "name": "<tool_name>",
  "arguments": { "input_data": { ... } }
}
```

- **Exceptions (NO `input_data` key):** `exit_sketch` → `{"name": "exit_sketch", "arguments": {}}`.
- **Direct top-level tools (do NOT wrap in `call_tool`):** `get_model_info`, `search_tools`, `reset_circuit_breaker`.
- **Never pass `"input_data": null`** on tools requiring a dict (`add_circle`, `add_line`, `add_spline`, `sketch_circular_pattern`, etc.).

## 2. Quick Tool Selection Map (Skip `search_tools`!)

| Task Needed | Exact Tools to Call (In Order) |
| :--- | :--- |
| Check open doc | `get_model_info` (direct) |
| New part (SW 2022) | `create_part` → `create_sketch` → *(entities)* → `exit_sketch` → feature → `save_file` → `close_model` |
| Revolved shell / vessel | `create_sketch("Front")` → `add_spline` (arcs) + `add_line` (walls) + `add_centerline` → `exit_sketch` → `create_revolve(angle=360)` |
| Extruded plate / flange | `create_sketch("Top")` → `add_circle` / `add_rectangle` → `exit_sketch` → `create_extrusion(depth=...)` |
| Circular bolt pattern (N×) | `create_axis(reference="y")` → `create_sketch("Top")` → `add_circle` (1 hole) → `exit_sketch` → `create_cut_extrude` → `pattern_circular` |
| Hole Wizard hole | `list_hole_sizes` (if unsure) → `create_hole` |
| Continuous helical screw | `create_helix` + `create_sweep` *(skip 13-station loft workaround)* |
| Sheet metal + flat DXF | `create_base_flange` → `add_edge_flange` → `export_flat_pattern` |
| Assembly build & mate | `create_assembly` → `insert_component` → `add_mate` → `check_interference` → `save_file` |
| Cutaway / transparent QC | `set_component_state(visible=false)` or `transparent=true` → `export_image` |
| Export STEP / Image | `export_step` / `export_image` |
| Full A3 drawing + BOM + GD&T | `generate_drawing_package` → `add_datum_tag` → `add_gtol` → `check_drawing` |

*Only call `search_tools` for specialized tools not listed below (e.g. `create_helix`, `create_base_flange`, `generate_drawing_package`, `add_gtol`, `add_datum_tag`).*

## 3. Exact Verified Schemas (Copy-Paste Ready)

- **`create_part`:** `{"name": "T01", "units": "mm", "material": "AISI Type 316L stainless steel", "template": "C:\\ProgramData\\SolidWorks\\SOLIDWORKS 2022\\templates\\Part.PRTDOT"}`
- **`create_assembly`:** `{"name": "MyAsm", "template": "C:\\ProgramData\\SolidWorks\\SOLIDWORKS 2022\\templates\\Assembly.ASMDOT"}`
- **`create_sketch`:** `{"plane": "Front", "sketch_name": "Profile1"}` *(or `"face_point": [x, y, z]` instead of `"plane"`)*
- **`add_spline`:** `{"points": [{"x": 0, "y": 0}, ...]}`
- **`add_line`:** `{"x1": 0, "y1": 0, "x2": 10, "y2": 0}`
- **`add_centerline`:** `{"x1": 0, "y1": 0, "x2": 0, "y2": 100}`
- **`add_circle`:** `{"center_x": 0, "center_y": 0, "radius": 10}`
- **`create_revolve`:** `{"angle": 360, "sketch_name": "Profile1"}`
- **`create_extrusion`:** `{"depth": 18, "sketch_name": "FlangeSketch", "both_directions": false}`
- **`create_cut_extrude`:** `{"depth": 20, "end_condition": "ThroughAllBoth", "sketch_name": "BoltHoleSketch"}`
- **`create_axis`:** `{"reference": "y"}` *(works for `"x"`, `"y"`, or `"z"`)*
- **`pattern_circular`:** `{"features": ["Cut-Extrude1"], "axis": "Axis1", "count": 16, "angle": 360, "equal_spacing": true}`
- **`insert_component`:** `{"file_path": "C:\\...\\part.SLDPRT", "x": 0, "y": 0, "z": 0}`
  - **CRITICAL:** `x, y, z` place the component's **bounding-box CENTER**, NOT its part origin!
- **`set_component_state`:** `{"component": "Part-1", "fixed": true, "visible": true, "transparent": false}`
- **`check_interference`:** `{}` *(or `{"components": [...], "include_hidden": false}`)*
- **`export_image`:** `{"file_path": "C:\\...\\out.png", "width": 1920, "height": 1080, "view_orientation": "isometric"}`
- **`export_step`:** `{"file_path": "C:\\...\\out.step"}`
- **`save_file`:** `{"file_path": "C:\\...\\part.SLDPRT", "overwrite": true}`
- **`close_model`:** `{"save": false}`

## 4. Verified SW 2022 SP5.0 Material Names

- `AISI Type 316L stainless steel` (product-contact pharma SS316L)
- `AISI 304` (jackets, cladding, flanges, legs, brackets)
- `6061 Alloy` (machined aluminum drive blocks/housings)
- `Polyurethane Foam Rigid` (native insulation library fallback when Mineral Wool is absent)
- `AISI 1020` (plain carbon steel gears/hardware)

## 5. Known Pitfalls (Do NOT Waste Turns Rediscovering)

1. **`sketch_circular_pattern` fails validation** when passed through `call_tool` (untyped schema). Always use **`create_axis` + `create_cut_extrude` + `pattern_circular`** instead.
2. **Always pass explicit SW 2022 `template` paths** (`Part.PRTDOT`, `Assembly.ASMDOT`) if a fresh SolidWorks session hasn't initialized default template prefs yet.
3. **Batch 3–6 sequential calls carefully** per turn (e.g., `add_spline` + `add_line` + `add_line` + `add_centerline`), then close saved parts (`close_model`) before starting the next to keep SolidWorks RAM light.
4. **`insert_component` uses bounding-box center:** Compute `(x_origin + bbox_center_offset)` or mate with `add_mate` (`entity_a`/`entity_b` or `face_a`/`face_b`) right after inserting.
5. **After Antigravity server restart:** Wait a few seconds if `call_mcp_tool` isn't attached yet; if RPC returns unavailable, reopen SolidWorks 2022 first.
