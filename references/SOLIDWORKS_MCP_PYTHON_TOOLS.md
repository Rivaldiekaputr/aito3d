# Dokumentasi Lengkap Tool `SolidworksMCP-python` (v2.2.0)

> **Status Koneksi:** Aktif & terverifikasi **PASS 4/4 (13/13 checks)** pada **SOLIDWORKS 2022 SP5.0 (`30.5.0`)** dengan Python `3.13.18` (`pywin32 312`).  
> Laporan selftest: [sw2022_selftest.md](./sw2022_selftest.md)

---

## 1. Cara Kerja di Antigravity (`SOLIDWORKS_MCP_TOOL_MODE=search`)

Server ini memiliki **197 tool** di dalam katalog resminya (~157 aktif pada mode `list` default di instalasi v2.2.0). Agar daftar tool tidak menghabiskan puluhan ribu token di setiap turn, Antigravity dikonfigurasi memakai mode **`search`**, sehingga yang tampil langsung hanya **4 tool pintu masuk**:

| Tool | Fungsi |
| :--- | :--- |
| `get_model_info` | Cek cepat dokumen yang sedang aktif (judul, path, tipe, konfigurasi, status rebuild, ukuran file). |
| `search_tools` | Cari tool lain dengan deskripsi bahasa alami (contoh: `"helix screw"`, `"drawing package BOM"`, `"sheet metal flange"`). |
| `call_tool` | Menjalankan tool hasil pencarian dengan argumen sesuai skema JSON-nya. |
| `reset_circuit_breaker` | Membuka kembali jeda otomatis jika panggilan sempat terblokir akibat error berulang. |

> **Catatan:** Sebagian tool berstatus `planned` (belum aktif, mengembalikan `not_supported`) atau `deprecated` (sudah digantikan tool baru). Mayoritas tool memerlukan SolidWorks berjalan; **14 tool** jalan tanpa SolidWorks sama sekali (VBA generator, compare, reset), dan **7 tool** cukup membaca file instalasi SolidWorks (`docs-discovery` & `list_hole_sizes`).

---

## 2. Apa Saja yang Bisa Dilakukan? (Sorotan untuk Proyek Farmasi)

Dibandingkan `hjbaard/SolidWorks-MCP` (88 tool) yang sebelumnya dipakai, **`SolidworksMCP-python`** menambahkan kapabilitas besar yang sangat berguna untuk proyek tangki farmasi, *auger feeder*, dan *filling machine*:

1. **Helix / Screw Auger Asli (`create_helix` + `create_sweep` + `create_cut_sweep`):** Tidak perlu trik loft 13-station lagi untuk membuat spiral kontinu pada *helical screw flighting*.
2. **Sheet Metal & Flat Pattern (`create_base_flange`, `add_edge_flange`, `create_sketched_bend`, `set_flat_pattern`, `export_flat_pattern`):** Siap membuat panel *control cabinet*, *guarding*, *bracket* tekuk, lalu ekspor pola bukaan DXF.
3. **Drawing Manufaktur Lengkap (`generate_drawing_package`, `insert_bom_table`, `add_balloons`, `add_gtol`, `add_datum_tag`, `insert_model_dimensions`, `arrange_dimensions`, `create_section_view`, `create_detail_view`):** Bisa membuat gambar 2D A3 lengkap, section view, detail view, dimensi tanpa tumpang-tindih, GD&T, datum, dan BOM.
4. **Thread Asli ISO (`create_thread`, `list_thread_sizes`):** Ulir luar/dalam dengan ukuran standar, pitch kasar/halus, dan *runout* ISO 3508.
5. **Equations & Configurations (`set_equation`, `create_configuration`, `activate_configuration`):** Satu variabel global bisa menggerakkan banyak dimensi sekaligus (mis. diameter & tinggi tangki).
6. **Topology ID Stabil (`list_faces`, `list_edges`, `list_ray_hits`, `set_point_marks`):** Pilih *face*/*edge* lewat ID yang tahan terhadap penambahan feature baru.
7. **Assembly Lanjutan (`create_exploded_view`, `pattern_components`, `mirror_components`, `replace_component`, `pack_and_go_assembly`).**
8. **Section Cut & Appearance (`set_model_section`, `set_appearance`, `set_display_state`):** Mempermudah QC potongan dalam (mis. internal gearbox atau baffle dalam tangki).
9. **Multi-body Solid Edit (`combine_bodies`, `split_body`, `move_copy_body`, `scale_body`, `save_body_as_part`).**
10. **Cek Desain & Verifikasi (`verify_model`, `check_interference`, `check_design_rules`, `measure_entities`).**

---

## 3. Pengaman Bawaan (`expect_document` & `error_type`)

- **`expect_document`:** Hampir semua tool modifikasi menerima parameter opsional `expect_document` (path/judul/nama file). Jika dokumen aktif di SolidWorks tidak cocok, operasi langsung ditolak (`unexpected_document`) tanpa mengubah model.
- **`SOLIDWORKS_MCP_ALLOW_VBA_SOURCE`:** Default `off` — server tidak menjalankan teks VBA mentah kecuali diizinkan secara eksplisit (`restricted` atau `full`).
- **Format Error Standar:** Semua kegagalan mengembalikan `error_type` yang jelas (`no_active_document`, `no_active_sketch`, `wrong_document_type`, `feature_not_built`, `solidworks_unavailable`, `circuit_open`, dll.) lengkap dengan `hint` langkah perbaikan.

---

## 4. Katalog Lengkap 197 Tool (27 Kategori)

### Modeling Tools (44)
Pembuatan dokumen, fitur 3D utama, Hole Wizard, sheet metal, referensi, pola, dan mate assembly.
- **Dokumen:** `open_model`, `create_part`, `create_assembly`, `create_drawing`, `close_model`, `set_units`, `rebuild_model`, `undo`
- **Solid & Fitur:** `create_extrusion`, `create_cut_extrude`, `create_revolve`, `create_sweep`, `create_cut_sweep`, `create_helix`, `create_loft`, `create_hole`, `list_hole_sizes`, `add_cosmetic_thread`, `create_shell`, `add_draft`, `create_rib`, `add_fillet`, `add_chamfer`
- **Sheet Metal:** `create_base_flange`, `add_edge_flange`, `create_sketched_bend`, `set_flat_pattern`
- **Pattern & Mirror:** `pattern_linear`, `pattern_circular`, `mirror_feature`
- **Referensi & Edit:** `create_reference_plane`, `create_reference_point`, `create_axis`, `get_dimension`, `set_dimension`, `rename_feature`, `select_feature`, `select_face_edges`, `delete_feature`, `suppress_feature`
- **Assembly Dasar:** `insert_component`, `add_mate`, `set_component_state`, `list_components`

### Sketching Tools (27)
Pembuatan & modifikasi sketch 2D di plane maupun planar face.
- `create_sketch`, `exit_sketch`, `check_sketch_fully_defined`
- **Geometri:** `add_line`, `add_circle`, `add_rectangle`, `add_arc`, `add_spline`, `add_centerline`, `add_polygon`, `add_ellipse`, `add_slot`, `add_sketch_text`, `set_sketch_text`
- **Modifikasi & Relasi:** `add_sketch_fillet`, `add_sketch_chamfer`, `sketch_trim`, `sketch_extend`, `set_construction_geometry`, `add_sketch_constraint`, `add_sketch_dimension`, `sketch_offset`, `sketch_convert_entities`, `sketch_mirror`, `sketch_linear_pattern`, `sketch_circular_pattern`, `sketch_tutorial_simple_hole`

### Sketch Reading & Curve Tools (4)
- `list_sketch_entities`, `sketch_fully_define`, `add_parabola`, `add_equation_curve`

### Cut, Dome & Face Tools (4)
- `create_cut_revolve`, `create_cut_loft`, `add_dome`, `delete_faces`

### Body Tools (6)
- `list_bodies`, `combine_bodies`, `split_body`, `move_copy_body`, `delete_bodies`, `scale_body`

### Thread Tools (2)
- `list_thread_sizes`, `create_thread`

### Equation Tools (3)
- `list_equations`, `set_equation`, `delete_equation`

### Appearance Tools (2)
- `set_appearance`, `get_appearance`

### Reference & Analysis Extras (4)
- `create_coordinate_system`, `create_center_of_mass_point`, `create_bounding_box`, `get_section_properties`

### Topology — Face & Edge Tools (5)
- `list_faces`, `list_edges`, `list_ray_hits`, `set_selection`, `set_point_marks`

### Feature Tree Tools (3)
- `move_feature`, `set_rollback_bar`, `create_feature_folder`

### Model View Tools (4)
- `get_model_view`, `set_model_view`, `set_display_state`, `set_model_section`

### Assembly Tools (5)
- `create_exploded_view`, `set_exploded_view`, `pattern_components`, `mirror_components`, `replace_component`

### Drawing Tools (15)
- `create_technical_drawing`, `create_drawing_view`, `add_drawing_view`, `list_drawing_views`, `create_section_view`, `create_detail_view`, `add_dimension`, `auto_dimension_view`, `add_note`, `add_balloons`, `auto_center_marks`, `update_sheet_format`, `update_title_block`, `check_drawing`, `get_drawing_contents`

### Drawing Automation Tools (7)
- `generate_drawing_package`, `insert_model_dimensions`, `arrange_dimensions`, `insert_bom_table`, `set_sheet_scale`, `add_gtol`, `add_datum_tag`

### Drawing Sheet Tools (3)
- `list_sheets`, `add_sheet`, `activate_sheet`

### Drawing Analysis Tools (1)
- `compare_drawing_versions`

### Engineering Data Tools (8)
- `list_model_dimensions`, `measure_entities`, `get_material`, `set_material`, `list_available_materials`, `get_custom_properties`, `set_custom_property`, `export_flat_pattern`

### Analysis & QC Tools (5)
- `calculate_mass_properties`, `get_mass_properties`, `check_interference`, `verify_model`, `check_design_rules`

### Export Tools (6)
- `export_step`, `export_iges`, `export_stl`, `export_pdf`, `export_dwg`, `export_image`

### File Management & Configuration Tools (20)
- `save_file`, `save_as`, `save_as_template`, `save_part`, `save_assembly`, `save_body_as_part`, `load_part`, `load_assembly`, `pack_and_go_assembly`, `get_file_properties`, `get_model_info`, `list_open_documents`, `activate_document`, `get_selected_entities`, `list_features`, `classify_feature_tree`, `list_configurations`, `create_configuration`, `activate_configuration`, `delete_configuration`

### Macro, Automation & VBA Generation Tools (12)
- **Eksekusi / Umum (2):** `execute_macro`, `generate_vba_code`
- **Generator VBA (10):** `generate_vba_extrusion`, `generate_vba_revolve`, `generate_vba_assembly_insert`, `generate_vba_drawing_views`, `generate_vba_batch_export`, `generate_vba_part_modeling`, `generate_vba_assembly_mates`, `generate_vba_drawing_dimensions`, `generate_vba_file_operations`, `generate_vba_macro_recorder`

### Template Management Tools (1)
- `compare_templates`

### Docs Discovery Tools (6) *(tidak perlu SolidWorks berjalan)*
- `discover_solidworks_docs`, `search_solidworks_api_help`, `lookup_api_interface`, `lookup_api_method`, `get_api_enum`, `find_related_api_members`

### Server Admin Tools (1)
- `reset_circuit_breaker`

---

## 5. Keterbatasan yang Perlu Diketahui
- Tidak memiliki tool **Weldments khusus** (structural member/gusset/cut-list) maupun **Simulation/FEA** (berbeda dengan `soheil-mp-solidworks-mcp`).
- Dokumentasi sumber asli per tool (lengkap dengan tabel parameter & contoh JSON) tersedia di [docs/user-guide/tool-catalog](./SolidworksMCP-python/docs/user-guide/tool-catalog/index.md).
- Untuk berpindah kembali ke `hjbaard`, lihat file backup [mcp_config.hjbaard.bak.json](./mcp_config.hjbaard.bak.json).
