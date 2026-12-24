# Laporan Hasil Pengujian `soheil-mp/solidworks-mcp` (`v0.1.0`) pada SOLIDWORKS 2024 SP2.0

> **Tujuan Pengujian:** Menguji jalur **`soheil-mp/solidworks-mcp`** (C# / .NET 10, *early-bound typed COM*, 161 tool) pada **SOLIDWORKS 2024 SP2.0** untuk melanjutkan perbaikan & QC `Reactor_220L_Master_v4`, membangun **100L Double Jacket Mixing Tank (`Mixing_Tank_100L`)**, serta membangun **90 kg (~100 L) Mobile Single-Wall Storage Tank (`Mobile_Tank_90kg`)**, lalu membandingkannya secara langsung terhadap **`hjbaard/SolidWorks-MCP`** dan **`SolidworksMCP-python`**.

- **Tanggal:** 24 Desember 2026
- **Lingkungan Uji:** Windows 11 · **SOLIDWORKS 2024 SP2.0 (`32.2.0.0115`)**, English, Y-up `Part.PRTDOT` · **.NET 10 SDK (`10.0.405`)**
- **Binary & Config:** `c:\Rivaldi\aito3d\references\soheil-mp-bin\sw2024\solidworks-mcp.exe` (`SWMCP_VBA=off`, `SWMCP_WRITE_ROOTS=c:\Rivaldi\aito3d`)
- **Dokumen Terkait:** [SOLIDWORKS_MCP_COMPARISON.md](./SOLIDWORKS_MCP_COMPARISON.md) · [SOLIDWORKS_MCP_PYTHON_TEST_REPORT.md](./SOLIDWORKS_MCP_PYTHON_TEST_REPORT.md) · [HJBAARD_SOLIDWORKS_MCP_TOOLS.md](./HJBAARD_SOLIDWORKS_MCP_TOOLS.md) · [fix_sw2024_typelib.ps1](./fix_sw2024_typelib.ps1)

---

## 1. Ringkasan Eksekutif

| Aspek | Hasil | Catatan |
| :--- | :---: | :--- |
| **Build & Kompilasi Lokal (SW 2024)** | **LULUS (0 error)** | Compile bersih terhadap 17 `SolidWorks.Interop.*.dll` (`32.2.0.115`) dalam 21 dtk |
| **Koneksi COM ke SW 2024 SP2.0** | **BERHASIL** | Setelah perbaikan registry TypeLib `SOLIDWORKS (2)` → `SOLIDWORKS` via `fix_sw2024_typelib.ps1` |
| **Kecepatan Modeling Part** | **Sangat Cepat** | `sketch_add` multi-entitas + `feature_extrude` / `revolve` / `sweep` selesai dalam 1–2 turn |
| **Kecepatan Assembly & Mate** | **Sangat Cepat** | `asm_insert` / `asm_component_move` / `doc_rebuild` **`0,13–0,14 dtk`** (jauh lebih cepat dari `SolidworksMCP-python` 22–45 dtk/mate) |
| **Akurasi & Proteksi ("No Fake Success")** | **Terbaik** | Rollback otomatis saat fitur gagal, verifikasi volume/cap/reflected faces, auto-backup file user |
| **Proyek yang Diselesaikan** | **3 Proyek Penuh** | `Reactor_220L_Master_v4` (QC 0 clash), `Mixing_Tank_100L` (33 komp.), `Mobile_Tank_90kg` (14 komp.) |
| **Rekomendasi Utama** | **PILIHAN #1** | Resmi menjadi **stack utama** untuk seluruh proyek pabrik farmasi ke depan |

**Kesimpulan utama:** **`soheil-mp/solidworks-mcp` terbukti paling cepat, paling presisi, dan paling andal** dari ketiga MCP yang sudah diuji langsung. Tugas yang sebelumnya memakan puluhan turn di Python MCP (mis. flange 12 lubang, handle sweep 3D, assembly 33 komponen, atau *full interference check* pada 160+ part) selesai dalam **1–3 turn dengan verifikasi matematis otomatis**.

---

## 2. Pengaturan & Perbaikan Lingkungan SW 2024

Saat migrasi dari SW 2022 ke SW 2024, ditemukan dua hal penting yang berhasil diselesaikan:

1. **Perbaikan Path Registry `TypeLib` (`TYPE_E_CANTLOADLIBRARY 0x80029C4A`):**
   - Sisa instalasi SW 2022 membuat registry `HKLM\SOFTWARE\Classes\TypeLib` dan `HKLM\SOFTWARE\SolidWorks\SOLIDWORKS 2024\Setup` menunjuk ke folder yang tidak ada (`C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS (2)\`).
   - Diperbaiki melalui [fix_sw2024_typelib.ps1](./fix_sw2024_typelib.ps1) (override path ke `C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\`) dan argumen build `-p:SolidWorksDir="C:/Program Files/SOLIDWORKS Corp/SOLIDWORKS/"`.
2. **Keamanan & Policy Workspace:**
   - `SWMCP_WRITE_ROOTS=c:\Rivaldi\aito3d` ditambahkan ke `mcp_config.json` agar server dapat menulis file part/assembly/STEP/PNG langsung di folder proyek.
   - `SWMCP_VBA=off` tetap aktif demi keamanan.

---

## 3. Proyek Nyata yang Berhasil Dikerjakan & Terverifikasi

### A. Penyelesaian `Mixing_Tank_v2` & Full QC `Reactor_220L_Master_v4.SLDASM`
- **Nozzle & Kubah:** Memastikan `T15_Powder_Inlet_DN150-1` (`X=245`), `T11_Manhole_DN250-1` (`Z=+196`), dan `T09-2` (`Z=-230`) tertanam 360° di kubah `T03` tanpa benturan.
- **Pembersihan Clash Master v4 (`222.013,56 mm³` → `0,000 mm³`):**
  - Menaikkan `Homogenizer-1` `+20 mm` (flush di atas `T10` `Y=1700`, menghapus clash `216.287,78 mm³`).
  - Menaikkan `27_Pneumatic_Gate_Valve-1` `+5 mm` & `26_Weigh_Hopper_WT101-1` `+10 mm` (menghapus clash `3.383,10` & `2.342,67 mm³`).
  - Menggeser seluruh kolom dosing (`Bellows`, `Gate`, `WT-101`) `-20 mm` di X ke `X = 245,000 mm` agar **100% konsentris** dengan `T15`.
- **Part Pendukung Baru (Anti-Floating & Proses):**
  - 4× `29_LoadCell_Hanger_WT101` (SS304, menopang bibir `WT-101` ke `Beam 900-4/5`).
  - 2× `30_Cabinet_Bracket` (SS304 hollow collar pada kolom kanan + kabinet dirapatkan ke `X=918`).
  - 1× `31_Valve_XV106_2in` (SS316L, katup drain sanitari di bawah `T13`).
- **Resize Hopper `WT-101`:** Diubah dalam 1 batch (`dimension_set`) dari `ID Ø332 / OD Ø364` → **`ID Ø460 / OD Ø492 mm`** sehingga keempat corong `Auger-1..4` masuk 100% ke mulut hopper dengan margin `+26,8 mm`.
- **Hasil Akhir:** `asm_interference` = **`0` clash (`0,000 mm³`)**, `doc_rebuild` = **`0,13 dtk` (0 error)**.

### B. Pembangunan `Mixing_Tank_100L.SLDASM` (Double Jacket 100L Baru)
- **33 komponen (14 part unik `T01`–`T14`)** di [Mixing_Tank_100L.SLDASM](file:///c:/Rivaldi/aito3d/buffer_tank_100L/Mixing_Tank_100L.SLDASM) + [Mixing_Tank_100L.STEP](file:///c:/Rivaldi/aito3d/buffer_tank_100L/Mixing_Tank_100L.STEP) (`711 KB`, AP214).
- Dimensi: Inner Shell SS316L `ID Ø500 / OD Ø506`, `H_s=500`, `H_h=150` (~100L working), Jacket SS304 gap `25 mm`, Isolasi `40 mm`, Cladding SS304 tepat **`OD Ø645,0 mm`**, flange `Ø610` + 12× baut M12 (`0,000 mm³` clash baut), 4× baffle CIP `12 mm`, 4× kaki `Y=0`, Manhole `DN150` tertanam penuh di kubah.

### C. Pembangunan `Mobile_Tank_90kg.SLDASM` (Tangki Penyimpanan Single-Wall 90 kg / ~100 L)
- **14 komponen (9 part unik `S01`–`S09`)** di [Mobile_Tank_90kg.SLDASM](file:///c:/Rivaldi/aito3d/mobile_tank_90kg/Mobile_Tank_90kg.SLDASM) + [Mobile_Tank_90kg.STEP](file:///c:/Rivaldi/aito3d/mobile_tank_90kg/Mobile_Tank_90kg.STEP) (`637 KB`, AP214).
- Fitur lengkap sesuai gambar teknik user: Single-wall SS316L `t=3 mm`, `ID Ø450 / OD Ø456`, `H_s=650`, head dish `75 mm`, Manway sanitari `Ø300` + crossbar & handwheel, 3× port Tri-Clamp 1", troli SS304 + 4 cradle lug, 4× roda caster rem `Ø100 mm`, handle dorong simetris (`S06_Push_Handle_90kg_v3`), valve drain `DN25`, serta selang fleksibel inlet & outlet `Ø32 mm` (3D sweep).

---

## 4. Perbandingan Langsung 3 MCP (Berdasarkan Uji Nyata SW 2022 & SW 2024)

| Kriteria | #1 `soheil-mp/solidworks-mcp` (`v0.1.0`) ⭐ | #2 `hjbaard/SolidWorks-MCP` (`v0.22.1`) | #3 `SolidworksMCP-python` (`v2.2.0`) |
| :--- | :--- | :--- | :--- |
| **Stack & COM** | **C# / .NET 10 early-bound typed COM** | Python `pywin32` early-bound (`makepy`) | Python `pywin32` dinamis + Pydantic |
| **Versi SW Uji** | **SW 2024 SP2.0 (`32.2.0`)** *(target 2025)* | **SW 2022 SP5.0 (`30.5.0`)** | **SW 2022 SP5.0 (`30.5.0`)** |
| **Kecepatan Assembly** | **Sangat Cepat** (`rebuild 0,13 dtk`, `move < 1 dtk`) | Cepat (`set_component_transform`) | Lambat (`add_mate` 22–45 dtk, `list_features` 88 dtk) |
| **Efisiensi Sketch & Fitur** | **1 call `sketch_add` banyak entitas** (polyline, slot, 12 lingkaran sekaligus) + `feature_sweep(circularProfileDiameterMm)` | Bagus (*composite primitives*) | 1 call per garis/lingkaran (banyak turn) |
| **Penempatan Komponen** | **`originMm` langsung di origin part** (verifikasi ≤ 1 µm) | Origin/transform | **Titik tengah bounding box** (harus hitung manual) |
| **Rollback & Keamanan** | **Auto-rollback + auto-backup dokumen user** | Volume/bbox check | Terbatas (`sketch_circular_pattern` gagal validasi) |
| **Cakupan Industri** | **161 tool** (Sheet metal, weldment, ISO hardware, 16 tool drawing, FEA) | 88 tool (tanpa sheet metal/weldment/FEA) | ~197 tool (drawing package overflow/timeout di 37 part) |

---

## 5. Kendala Teknis & Pembelajaran Penting

1. **Reconnect setelah Antigravity Restart:**
   - Jika server Antigravity restart saat `SLDWORKS.exe` masih terbuka, `GetActiveObject` bisa gagal (`NOT_CONNECTED`). Solusi cepat: `Stop-Process -Name SLDWORKS -Force` lalu panggil `sw_connect(launch=true)` (terhubung bersih dalam ~18 dtk).
2. **`body_move` vs `feature_mirror`:**
   - Fitur `MoveCopyBody` memodifikasi nama body, sehingga jika ingin me-mirror fitur simetris lebih bersih menggambar langsung pada face/plane target lalu `feature_mirror` terhadap plane simetri (terbukti 10/10 wajah terverifikasi pada `S06_Push_Handle_90kg_v3`).
3. **Peningkatan Standar QC Global (`cad-assembly-qc-rules`):**
   - Dari temuan offset `20 mm` pada `Bellows ↔ T15`, skill global [cad-assembly-qc-rules](file:///c:/Rivaldi/aito3d/references/skills/cad-assembly-qc-rules/SKILL.md) sudah diperbarui dengan aturan wajib: **cek numerik coaxial (`|ΔX|, |ΔZ| ≤ 0,1 mm`)**, **cek flush-contact vertikal (`ΔY ≤ 0,1 mm`)**, **close-up junction** (tidak hanya `zoomToFit`), dan **rumus tanam kubah ellipsoidal**.
4. **Warning Sistem Minor:**
   - Saat membuka file lama, muncul catatan perubahan opsi sistem `Double 2` (tidak memengaruhi geometri maupun hasil ekspor STEP).

---

## 6. Status Akhir & Kesiapan Produksi

Seluruh pipeline CAD berbasis **`soheil-mp/solidworks-mcp` + SW 2024 SP2.0 + skill `cad-assembly-qc-rules`** sudah **siap pakai untuk produksi desain pabrik farmasi** (vessel berjaket/single-wall, troli, skid, dosing powder, perpipaan sanitari, dan *step export*). Tahap berikutnya yang belum diuji live pada stack baru ini adalah **16 tool 2D Manufacturing Drawing** (`drw_*` + BOM + GD&T) yang siap diuji kapan saja saat masuk fase gambar kerja.

---

## 7. Daftar Lengkap 161 Tool & Fitur (15 Toolset)

Seluruh daftar berikut bersumber langsung dari [docs/tools.md](./soheil-mp-solidworks-mcp/docs/tools.md) (`solidworks-mcp v0.1.0`, total **161 tool**).

### A. Session (5)
- `sw_status` — Cek status koneksi, versi SW, dokumen terbuka (`owned`/`adopted`/`foreign`), sketch aktif, dialog, dan `recentOps`.
- `sw_connect` — Attach ke SW yang berjalan atau luncurkan SW (`launch=true`) tanpa membuka instance ganda.
- `sw_help` — Panduan built-in (`conventions`, `entityref`, `workflow_plate`, `workflow_enclosure`, `editing`, `recovery`, `tools`).
- `dialog_list` — Daftar popup/dialog modal SolidWorks yang terlihat (tetap jalan saat COM terblokir).
- `dialog_respond` — Menekan tombol dialog berdasarkan handle (`confirm=true` untuk aksi destruktif).

### B. Documents (10)
- `doc_new` — Buat Part, Assembly, atau Drawing baru (default MMGS, A3 landscape ISO untuk drawing).
- `doc_open` — Buka `.sldprt`/`.sldasm`/`.slddrw` atau impor **STEP / IGES / Parasolid / SAT / STL**.
- `doc_save` — Simpan (`inPlace`, `as`, `copy`) dengan auto-backup untuk file user.
- `doc_close` — Tutup dokumen milik server (`save` / `discard`).
- `doc_activate` — Pindah dokumen target; `allowEdit=true` mengizinkan edit dokumen user + membuat backup otomatis.
- `doc_list` — Daftar seluruh dokumen terbuka beserta handle (`D1`, `D2`, ...), access, dan status `dirty`.
- `doc_rebuild` — Rebuild (`force=true`) + laporan error/warning (*What's Wrong*) dan durasi.
- `doc_undo` — Undo 1–50 langkah yang dibuat server pada dokumen yang diizinkan.
- `doc_units_set` — Ubah sistem unit (`mmgs`, `cgs`, `mks`, `ips`).
- `doc_pack` — **Pack and Go** lengkap beserta drawing & referensi terisolasi ke folder target.

### C. Inspect & QC (15)
- `model_info` — Ringkasan tipe, unit, konfigurasi, material, body, volume, luas, massa, CoM, dan bounding box.
- `feature_list` — Feature tree lengkap beserta error/warning, status suppress, parent, dan absorbed sketches.
- `face_list` — Query face berdasarkan filter (`surface`, `normal`, `parallelTo`, `radiusMm`, `near`, `extreme`, `feature`, `body`, `component`).
- `edge_list` — Query edge berdasarkan filter (`curve`, `parallelTo`, `radiusMm`, `lengthMm`, `ofFace`, `loop`).
- `vertex_list` — Daftar vertex berdasarkan filter lokasi/fitur.
- `body_list` — Daftar solid/surface body (`id`, volume, luas, bbox, jumlah face/edge).
- `model_measure` — Ukur jarak, sudut, `dx/dy/dz`, panjang, luas, keliling, radius/diameter antar dua entitas.
- `model_mass` — Properti massa, densitas, momen inersia utama, & tensor inersia.
- `model_section` — Properti penampang (*section properties*).
- `model_check` — Cek validitas geometri (`IBody2.Check3`), **draft**, **undercut**, dan **wall thickness** (ray cast).
- `model_review` — Audit kesehatan model (*design review*).
- `model_compare` — Bandingkan dua revisi part/assembly (selisih volume, massa, fitur, dan dimensi).
- `model_cost` — Estimasi biaya manufaktur (*SOLIDWORKS Costing*: material, proses, setup).
- `model_cut_list` — Cut list fabrikasi untuk part weldment & sheet metal.
- `view_screenshot` — Tangkap PNG (`iso`, `front`, `back`, `left`, `right`, `top`, `bottom`, `trimetric`, `dimetric`, `current`) + **3D section view**.

### D. Sketch (18)
- `sketch_start` — Buka sketch 2D (plane/planar face) atau **3D sketch** (`threeD=true`).
- `sketch_add` — Gambar banyak entitas dalam 1 call: `line`, `centerline`, `polyline`, `rectangle`, `circle`, `arc`, `slot`, `polygon`, `ellipse`, `spline`, `point`, `text`.
- `sketch_finish` — Selesaikan & tutup sketch aktif.
- `sketch_edit` — Edit ulang sketch yang sudah ada.
- `sketch_info` — Baca informasi entitas, relasi, dan status kontur sketch.
- `sketch_dimension_add` — Tambah dimensi sketch.
- `sketch_relation_add` — Tambah relasi geometri (*horizontal*, *vertical*, *tangent*, *coincident*, dll.).
- `sketch_trim` / `sketch_extend` — Potong atau perpanjang segmen sketch.
- `sketch_offset` — Offset segmen sketch.
- `sketch_fillet` / `sketch_chamfer` — Fillet dan chamfer sudut 2D di sketch.
- `sketch_pattern` / `sketch_mirror` — Pola linear/circular & mirror entitas sketch.
- `sketch_convert` — *Convert Entities* dari edge/face model ke sketch.
- `sketch_construction_set` — Ubah segmen menjadi/dari *construction geometry*.
- `sketch_delete` — Hapus segmen sketch.
- `sketch_import` — Impor profil **DXF / DWG** ke dalam sketch.

### E. Features & Parametric Dimensions (30)
- `feature_extrude` — Extrude boss/cut (`blind`, `through_all`, `through_all_both`, `mid_plane`, `draftDeg`, `merge`).
- `feature_revolve` — Revolve boss/cut (penuh 360° atau parsial + dua arah).
- `feature_sweep` — Sweep boss/cut (`circularProfileDiameterMm` langsung atau profil tertutup + guide curves).
- `feature_loft` — Loft boss/cut antar profil + guide curves.
- `feature_fillet` / `feature_chamfer` — Fillet (constant, variable, face, full-round) dan chamfer.
- `feature_shell` — Rongga shell berdinding seragam/multi-ketebalan.
- `feature_hole` — **Hole Wizard** standar ISO/ANSI (clearance, counterbore, countersink, tapped).
- `feature_draft` / `feature_rib` — Draft kemiringan & rib/gusset penguat.
- `feature_helix` — Kurva helix/spiral untuk ulir atau pegas.
- `feature_thread` / `feature_thread_cosmetic` — Ulir *modeled* 3D maupun ulir kosmetik.
- `feature_split_line` — Split line proyeksi/siluet pada face.
- `feature_deform` — Wrap, dome, dan indent.
- `feature_pattern_linear` / `feature_pattern_circular` / `feature_pattern_curve` / `feature_pattern_fill` / `feature_mirror` — Pola fitur & mirror.
- `feature_info` / `feature_delete` / `feature_suppress_set` / `feature_rename` / `feature_rollback` — Manajemen feature tree.
- `dimension_list` / `dimension_set` / `dimension_tolerance_set` — Baca, ubah dimensi batch (dengan auto-rollback), dan atur toleransi/fit.
- `feature_recognize` — **FeatureWorks** untuk mengenali fitur pada body impor STEP/IGES.
- `mold_split` — Pembuatan *core & cavity* cetakan (*mold tooling*).

### F. Reference Geometry (5)
- `ref_plane` — Plane referensi (offset, angle, parallel, perpendicular, midplane).
- `ref_axis` — Axis referensi.
- `ref_point` — Titik referensi.
- `ref_coordsys` — Sistem koordinat lokal (*Coordinate System*).
- `ref_curve` — Kurva referensi (*projected*, *composite*, *XYZ curve*).

### G. Bodies, Direct Face Edit & Surfaces (15)
- `body_combine` / `body_split` / `body_move` / `body_delete` / `body_save` — Operasi multibody (`add`/`subtract`/`common`, split, move/copy/rotate, save body as part).
- `part_derive` — *Derived / Mirrored part*.
- `face_edit` — **Direct Editing** pada body impor/native (*delete & heal*, *offset*, *move face*).
- `surface_extrude` / `surface_revolve` / `surface_planar` / `surface_offset` / `surface_fill` / `surface_knit` / `surface_trim` / `surface_thicken` — Pemodelan permukaan penuh hingga *thicken* menjadi solid.

### H. Sheet Metal (7)
- `sheetmetal_base_flange` — Base flange & parameter K-factor/ketebalan plat.
- `sheetmetal_edge_flange` — Edge flange sepanjang tepi plat.
- `sheetmetal_miter_flange` — Miter flange mengelilingi sudut (tray tertutup/box).
- `sheetmetal_hem` — Hem tepi plat (*closed*, *open*, *teardrop*, *rolled*).
- `sheetmetal_bend` — *Sketched bend* pada plat.
- `sheetmetal_flatten` — Bentangkan/lipat plat (*flat pattern*).
- `sheetmetal_export_flat` — Ekspor flat pattern langsung ke **DXF / DWG**.

### I. Weldments / Rangka & Skid (2)
- `weldment_member` — Profil struktural (*tube, pipe, channel, angle, beam*) sepanjang sketch 2D/3D (miter/butt).
- `weldment_finish` — Trim/extend antar profil, **end cap**, **gusset**, dan **weld bead**.

### J. Assembly (15)
- `asm_part_new` — Buat part baru langsung di dalam konteks assembly.
- `asm_insert` — Sisipkan part/sub-assembly pada **`originMm` presisi** (`≤ 1 µm`) + rotasi opsional.
- `asm_component_list` — Daftar komponen (`originMm`, matriks rotasi, `box`, status mate, opsi `allLevels=true`).
- `asm_component_move` — Pindahkan/putar komponen *floating* (`absolute` atau offset relatif).
- `asm_component_set` — Fix/float, suppress/unsuppress, resolved/lightweight, visible/hidden, switch config.
- `asm_mate_add` — Mate standar & lanjut (`coincident`, `concentric`, `parallel`, `perpendicular`, `tangent`, `distance`, `angle`, `lock`, `symmetric`, `width`, `hinge`, `gear`, `rack_pinion`, *limit distance/angle*).
- `asm_mate_list` — Daftar semua mate beserta nama dimensi, tipe, alignment, dan status error.
- `asm_interference` — Deteksi benturan (`volumeMm3`, `centerMm`, `includeCoincident`, cross-check overlap body).
- `asm_pattern` — Pola komponen linear, circular, dan mirror (*opposite-hand* part opsional).
- `asm_replace` — Ganti komponen ke file part/assembly baru (`allInstances`, `reattachMates`).
- `asm_structure` — Bentuk sub-assembly baru atau *dissolve* sub-assembly.
- `asm_explode` — Buat *exploded view* untuk dokumentasi.
- `asm_bom` — Ekstrak Bill of Materials (data JSON / CSV).
- `hardware_part` / `asm_fastener` — Part standar ISO (baut, mur, ring, dowel pin, bearing) dan pemasangan baut otomatis ke lubang beserta ring & mur.

### K. 2D Manufacturing Drawing (16)
- `drw_sheet_setup` / `drw_sheet_add` — Atur ukuran kertas/skala/proyeksi & tambah sheet baru.
- `drw_views_standard` / `drw_view_projected` / `drw_view_section` / `drw_view_detail` / `drw_view_add` / `drw_view_edit` — Standard 3 views, projected, section, detail, auxiliary/flat-pattern, broken view & broken-out section.
- `drw_dimension_add` / `drw_dimensions_auto` — Dimensi manual maupun *Insert Model Items*.
- `drw_center_marks` — Center marks & centerlines otomatis.
- `drw_annotation_add` / `drw_note_add` — Datum, surface finish, GD&T geometric tolerance frames, weld symbols, balloons, dan catatan teknik.
- `drw_bom_add` / `drw_table_add` — Tabel BOM, Hole Table, Revision Table, dan Cut-List Table.
- `drw_info` — Inspeksi status sheet & view pada drawing aktif.

### L. Export (2)
- `model_export` — Ekspor ke **STEP (AP203/214/242)**, **IGES**, **Parasolid**, **STL**, **3MF**, **PNG**, **JPG**, **eDrawings**, serta **PDF / DWG / DXF** dari drawing.
- `model_export_all` — Paket rilis manufaktur sekaligus (STEP per model + PDF per drawing + flat DXF per sheet metal + BOM).

### M. Properties, Materials, Equations & Configurations (15)
- `material_list` / `material_set` / `material_add` — Daftar, terapkan, dan tambah material kustom.
- `prop_list` / `prop_set` / `prop_delete` — Custom properties (PartNo, Description, Material, dsb.).
- `equation_list` / `equation_set` / `equation_delete` — Persamaan & variabel global.
- `config_list` / `config_add` / `config_activate` / `config_delete` / `config_table` — Konfigurasi & design-table style.
- `appearance_set` — Atur warna/tampilan visual part/face.

### N. Simulation / FEA (5)
- `sim_static` — Analisis tegangan statis (*linear/nonlinear*, part & assembly, kontak lokal, *mesh convergence*, fixture `fixed/roller/symmetry/hinge`, beban `pressure/force/gravity`, hasil von Mises, displacement, safety factor, reaksi, laporan Word).
- `sim_run` — Analisis *frequency*, *buckling*, dan *steady-state thermal*.
- `sim_plot` — Ekspor plot hasil simulasi menjadi gambar.
- `sim_list` / `sim_delete` — Daftar & hapus studi simulasi.

### O. Automation (1)
- `vba_run` — Jalankan makro VBA (*last resort*, mati secara default `SWMCP_VBA=off`).
