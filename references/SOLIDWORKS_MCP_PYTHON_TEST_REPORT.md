# Laporan Hasil Pengujian `SolidworksMCP-python` (v2.2.0) pada SOLIDWORKS 2022 SP5.0

> **Tujuan Pengujian:** Menguji jalur baru **`SolidworksMCP-python`** (`andrewbartels1/SolidworksMCP-python`) untuk melanjutkan desain & revisi **220L Double Jacket Mixing Tank (`Mixing_Tank_v2`)** dan integrasinya ke **`Reactor_220L_Master_v4.SLDASM`**, sekaligus membandingkan kecepatan dan kenyamanannya terhadap **`hjbaard/SolidWorks-MCP`**.

- **Tanggal:** 24 Desember 2026
- **Lingkungan Uji:** Windows 11 · SOLIDWORKS 2022 SP5.0 (`revision 30.5.0`, English, Y-up `Part.PRTDOT`)
- **Konfigurasi MCP:** `uvx.exe --python 3.13 solidworks-mcp-python --year 2022` (`Python 3.13.18`, `pywin32 312`, `SOLIDWORKS_MCP_TOOL_MODE=search`)
- **Dokumen Terkait:** [sw2022_selftest.md](./sw2022_selftest.md) · [SOLIDWORKS_MCP_PYTHON_TOOLS.md](./SOLIDWORKS_MCP_PYTHON_TOOLS.md) · [HJBAARD_SOLIDWORKS_MCP_TOOLS.md](./HJBAARD_SOLIDWORKS_MCP_TOOLS.md) · [SOLIDWORKS_MCP_COMPARISON.md](./SOLIDWORKS_MCP_COMPARISON.md)

---

## 1. Ringkasan Eksekutif

| Aspek | Hasil | Catatan |
| :--- | :---: | :--- |
| **Koneksi & Selftest SW 2022** | **LULUS (4/4 area, 13/13 cek)** | Berjalan baik di SW 2022 SP5.0 walau repo resminya menargetkan SW 2026 |
| **Pembuatan Part (`T01`–`T15`)** | **BERHASIL** | Akurasi volume & geometri sangat baik (`revolve`, `cut_extrude`, `pattern_circular`) |
| **Kecepatan Modeling Part** | **Cepat** | `revolve` ~1,2 dtk, `cut_extrude` ~1,1 dtk, `pattern_circular` ~1,1 dtk, `export_image` ~0,8 dtk |
| **Kecepatan Assembly & Mate** | **LAMBAT** | `insert_component` ~29 dtk, `add_mate` ~22–45 dtk/mate, `list_features` ~1 mnt 28 dtk |
| **Drawing Otomatis (`generate_drawing_package`)** | **KURANG OPTIMAL** | BOM 14 item keluar batas sheet A3 (`349,3 > 297 mm`); mode `include_bom: false` *timeout* 3 menit pada assembly 37 part |
| **Keputusan Lanjut** | **Beralih ke Opsi A** | Upgrade ke **SOLIDWORKS 2024** untuk menguji **`soheil-mp-solidworks-mcp`** (C# / .NET 10, *early-bound COM*, 161 tool) |

**Kesimpulan utama:** `SolidworksMCP-python` **mampu dan akurat** untuk membangun part maupun assembly di SW 2022, serta mode `SOLIDWORKS_MCP_TOOL_MODE=search` sangat hemat token. Namun untuk **assembly menengah–besar (37+ komponen)** dan **auto-drawing**, overhead per-langkah dan lambatnya panggilan assembly membuatnya jauh lebih lama dibandingkan `hjbaard/SolidWorks-MCP`.

---

## 2. Pengukuran Performa Nyata (Benchmark Sesi)

Angka berikut diambil langsung dari `execution_time` dan durasi tool selama pembangunan `T15_Powder_Inlet_DN150` dan pengeditan `Mixing_Tank_v2.SLDASM` (37–38 komponen):

| Operasi Tool | Durasi Terukur | Catatan |
| :--- | :---: | :--- |
| `add_line` / `add_centerline` / `add_circle` | **0,01 – 0,05 dtk** | Sangat cepat, tapi harus dipanggil satu-satu per entitas |
| `create_sketch` | **1,4 – 1,5 dtk** | — |
| `create_revolve` (360°) | **0,87 – 1,20 dtk** | Akurat (`T15`: `743.929,14 mm³`, 1 solid body) |
| `create_cut_extrude` | **0,85 – 1,13 dtk** | Akurat (`T15` M12 hole: `-1.583,36 mm³` exact) |
| `pattern_circular` (8×) | **1,10 dtk** | Akurat (`T15`: `-11.083,54 mm³` exact) |
| `create_axis` (Y) | **6,6 – 6,8 dtk** | Relatif lama untuk 1 reference axis |
| `export_image` (PNG) | **0,80 – 0,85 dtk** | Cepat & tajam untuk QC visual |
| `suppress_feature` (mate) | **0,57 – 0,75 dtk** | Berhasil menonaktifkan mate by name (`Coincident1`, `Distance1`, dll.) |
| `open_model` (`Mixing_Tank_v2.SLDASM`) | **4,2 dtk** | — |
| `list_components` (37 part) | **9,2 dtk** | — |
| `verify_model` (37 part) | **16,5 dtk** | Mengembalikan bbox & `mate_count` dengan rapi |
| `list_model_dimensions` (assembly) | **20,8 dtk** | Tidak menampilkan dimensi dari *distance mate* |
| `insert_component` (`T15` ke asm) | **29,4 dtk** | Lambat untuk 1 insert |
| `add_mate` (`coincident` / `distance`) | **21,8 – 44,8 dtk / mate** | Bottleneck terbesar pada assembly 37 komponen |
| `list_features` (`max_assembly_depth: 0`) | **~1 mnt 28 dtk** | Output sangat besar (378 KB) & tidak masuk ke sub-feature `MateGroup` |

---

## 3. Kendala Teknis & Keterbatasan yang Ditemukan

1. **Tidak ada tool manipulasi assembly lengkap:**
   - Tidak tersedia `set_component_transform`, `delete_component`, maupun `list_mates`.
   - `insert_component` menempatkan **titik tengah bounding box**, bukan origin part — sehingga posisi vertikal/offset harus dihitung manual atau di-mate ulang.
   - Komponen horizontal (seperti nozzle jaket `T12h`) harus dimodelkan langsung dalam orientasi sumbu lokal `+X`.
2. **Bug validasi & schema pada beberapa tool:**
   - `sketch_circular_pattern` gagal validasi Pydantic melalui `call_tool` (workaround: selalu gunakan `create_axis` + `create_cut_extrude` + `pattern_circular`).
   - `input_data: null` ditolak pada tool yang meminta dict (`suppress_feature`, `add_line`, dll.); sebaliknya `exit_sketch` dan `list_components` tidak boleh diberi key `input_data`.
3. **Keterbatasan `list_features` & `list_model_dimensions` pada assembly:**
   - `list_features` tetap mengembalikan fitur dari seluruh 37 komponen meski `max_assembly_depth: 0`, dan **tidak membaca isi `MateGroup`**, sehingga nama mate harus ditebak/dilacak manual (`Coincident1`, `Distance1`, dll.).
   - `list_model_dimensions` hanya mengembalikan dimensi `LocalCirPattern1..3`, bukan dimensi *distance mate*.
4. **Auto-Drawing (`generate_drawing_package`):**
   - Pada `Mixing_Tank_v2.SLDASM` (37 part dengan kurva spline dome), tabel BOM 14 item melebar keluar batas sheet A3 (`349,3 mm > 297 mm`).
   - Saat dijalankan dengan `include_bom: false`, proses *auto-dimension* mengalami *timeout* 3 menit. Tool ini lebih cocok untuk **single part** (seperti `T02`, `T03`) dibanding assembly kompleks.
5. **Overhead Multi-Turn:**
   - Karena `add_line` / `add_circle` / `exit_sketch` / `create_revolve` terpisah per call (tidak seperti *composite tool* `add_revolved_profile` milik `hjbaard`), jumlah turn dan risiko race/stall lebih tinggi. *(Mitigasi sebagian sudah dirangkum ke skill global `solidworks-mcp-python-guide`.)*

---

## 4. Perbandingan Praktis: `SolidworksMCP-python` vs `hjbaard/SolidWorks-MCP`

| Kriteria | `SolidworksMCP-python` (v2.2.0) | `hjbaard/SolidWorks-MCP` (v0.22.1) |
| :--- | :--- | :--- |
| **Gaya COM** | `pywin32` (dinamis + Pydantic layer) | `pywin32` **early-bound (`makepy` dispid)** |
| **Granularitas Tool** | Halus (1 entitas sketch per call) | *Composite* (profil penuh / primitif langsung) |
| **Kecepatan Assembly** | Lambat (22–45 dtk per mate) | Jauh lebih cepat (`set_component_transform` langsung) |
| **Jumlah Tool** | ~197 (mode `search` hemat token) | 88 tool terkurasi |
| **Drawing & Sheet Metal** | Lebih kaya secara fitur, tapi lambat/overflow pada assembly besar | Dasar (`make_drawing` A4 otomatis) |
| **Analisa Gerak** | — | Ada `check_motion` & `swept_region` |

---

## 5. Hasil Pekerjaan yang Sudah Tersimpan Aman (Status Sebelum Upgrade SW 2024)

Seluruh file berikut sudah tersimpan di disk di folder `c:\Rivaldi\aito3d\buffer_tank_220L\`:

### A. Part `Mixing_Tank_v2` (`mixing_tank_v2\`)
- `T01_Inner_Shell_SS316L.SLDPRT` — ID `650` / OD `656`, `H_s=700`, ellipsoidal bawah `H_h=200` (SS316L)
- `T02_Main_Flange_Bottom.SLDPRT` — `Ø780 × 18`, 16× `Ø14` BCD `Ø740` (SS304)
- `T03_Top_Head_Flanged.SLDPRT` — Ellipsoidal `H_h=200` + flange `Ø780 × 18` (SS316L)
- `T04_Jacket_SS304.SLDPRT` — ID `716` / OD `722` (SS304)
- `T05_Insulation_MW.SLDPRT` — `t = 50 mm`, OD `822` (Polyurethane Foam Rigid)
- `T06_Outer_Cladding_SS304.SLDPRT` — `t = 1,5 mm`, **OD `825,00 mm`** (SS304)
- `T07_Baffle_Plate.SLDPRT` — 4× baffle `W_b=55`, celah CIP `15 mm` (SS316L)
- `T08_Support_Leg.SLDPRT` — 4× kaki pipa `Ø60`, base plate `Ø140`, gusset (SS304)
- `T09_Nozzle_1p5in_Flanged.SLDPRT` — Nozzle `1,5"` flanged (SS316L)
- `T10_Nozzle_Center_Port.SLDPRT` — Center port `Ø60,3` flanged (SS316L)
- **`T11_Manhole_DN250.SLDPRT`** — **Sudah diperpanjang** (`neck +130 mm`, tinggi total **`224 mm`**, `Y_local = -130..+94`, 1 solid body)
- `T12h_Nozzle_Jacket_1in_X.SLDPRT` — Nozzle jaket `1"` horizontal arah `+X` (SS304)
- `T13_Nozzle_Drain_2in.SLDPRT` — Nozzle drain bawah `2"` (SS316L)
- `T14_Bolt_M12_Hex.SLDPRT` — Baut M12 × 54 (SS304)
- **`T15_Powder_Inlet_DN150.SLDPRT`** — **Selesai baru & tersimpan** (`Ø160 OD / Ø150 ID`, flange `Ø210`, 8× `Ø12` BCD `Ø185`, tinggi `222 mm`, `731.262,24 mm³`, SS316L)

### B. Assembly & Export
- `Mixing_Tank_v2.SLDASM` *(dalam transisi perbaikan posisi `T11` & `T09-2`)* — `T15` sudah berhasil di-insert di `(245, 1551, 0)`; `T11` baru diberi 2 mate (`Right Plane` coincident + `Front Plane` distance `196`), **belum sempat di-save** setelah mate terakhir dibatalkan.
- `Mixing_Tank_v2.STEP` (`931 KB`) — export versi sebelum penambahan `T15`.
- `Reactor_220L_Master_v4.SLDASM` — `Mixing_Tank-1` sudah diganti menjadi `Mixing_Tank_v2-1` (0 clash terhadap tangki v2).

### C. Catatan Posisi Nozzle untuk Penyelesaian Nanti (di SW 2024)
Hasil pengecekan geometri terhadap kubah `T03` ($a=328,\; b=203,\; y_{\text{tan}}=1418$):
- **`T15_Powder_Inlet_DN150`** di `(X=+245, Z=0, Y=1440..1662)` → `r_neck_max = 325 < 328 mm` (masuk ke kubah `5,4 mm`), sejajar dengan bawah `28_Flexible_Bellows` (`Y = 1662`).
- **`T11_Manhole_DN250`** (tinggi `224 mm`, `r_neck=130`, `r_flange=165`) di depan `(X=0, Z=+196)` dengan `Top Plane` di **`Y = 1568`** (`Y_bot = 1438` masuk `2,4 mm` ke kubah di `r=326`; `Y_top = 1662` berada `24 mm` di bawah flange `T10` `Y=1686`, jarak radial ke pipa `T10` `r=30,15` tersisa `~0,85 mm` — wajib diverifikasi dengan `check_interference`!).
- **`T09-2` (Vent `1,5"`)** dipindah ke belakang `(X=0, Z=-230)` agar bebas benturan.

*(Temuan QC lama pada `Reactor_220L_Master_v4` yang masih opsional untuk dirapikan: hanger load-cell `WT-101`, bracket `Control_Cabinet`, overlap `WT-101 ↔ Gate` `2.342,7 mm³`, valve `XV-106` di drain `T13`, dan baut `Homogenizer ↔ T10`.)*

---

## 6. Rencana Langkah Selanjutnya — Opsi A (Upgrade ke SOLIDWORKS 2024 + `soheil-mp`)

1. **Backup proyek SW 2022:** Salin folder `c:\Rivaldi\aito3d\buffer_tank_220L\` ke folder backup (karena file yang sudah di-save di SW 2024 tidak bisa dibuka kembali di SW 2022).
2. **Install SOLIDWORKS 2024** *(atau SW 2025 SP1.2+ jika tersedia; pastikan template `.prtdot` menggunakan **Y-up**).*
3. **Siapkan `.NET 10 SDK`** dan build **`soheil-mp-solidworks-mcp`** dari `c:\Rivaldi\aito3d\references\` mengarah ke `SolidWorks.Interop.*.dll` instalasi SW 2024 lokal.
4. **Update `mcp_config.json`** ke `soheil-mp-solidworks-mcp` (backup config Python sebelumnya bila diperlukan) dan jalankan *live selftest*.
5. **Lanjutkan finishing `Mixing_Tank_v2` & `Reactor_220L_Master_v4`** (bereskan mate `T11`, `T15`, `T09-2`, cek interferensi, export gambar & drawing manufaktur lengkap).
