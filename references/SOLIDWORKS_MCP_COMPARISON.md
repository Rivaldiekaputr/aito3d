# Laporan Perbandingan & Analisis 7 SolidWorks MCP Server

> **Konteks Penggunaan:** Otomasi desain SolidWorks berbantuan AI untuk kebutuhan **pabrik farmasi** — seperti **tanki buffer (pressure/sanitary vessel)**, **filling machine**, **skid & rangka (weldment frame)**, **enclosure/guarding (sheet metal)**, **piping/tubing**, **assembly mekanis**, **drawing manufaktur (GD&T, BOM, simbol las)**, serta **simulasi struktur dasar**.

Tanggal analisis: 23 Desember 2026
Lokasi referensi: `c:\Rivaldi\aito3d\references\`

---

## 1. Ringkasan Eksekutif & Urutan Ranking

Berdasarkan kelengkapan fitur CAD, arsitektur keamanan & reliabilitas COM, kemampuan verifikasi geometri otomatis, dukungan assembly/drawing/sheet metal/weldment/simulasi, serta status pengujian nyata (*live-tested*) terhadap SolidWorks, berikut adalah urutan **dari yang paling powerful ke yang paling dasar**:

| Peringkat | Repository | Bahasa / Stack | Jumlah Tool | Versi SolidWorks | Cocok untuk Farmasi? |
| :---: | :--- | :--- | :---: | :--- | :--- |
| **#1** | **`soheil-mp-solidworks-mcp`** | C# / .NET 10 | **161** (15 toolset) | **SW 2025 SP1.2** *(teruji)*; deteksi registry 2023–2026 | **Paling Direkomendasikan (Utama)** |
| **#2** | **`SolidworksMCP-python`** | Python 3.13+ (`pywin32`) | **197** *(~123 aktif MCP)* | **SW 2026** *(teruji)*; lainnya belum teruji | **Sangat Baik (Alternatif Python / Otomasi)** |
| **#3** | **`SolidWorks-MCP`** (`hjbaard`) | Python 3.11+ (`pywin32` early-bound) | **88** | **SW 2020–2027** *(2019 SP3 hampir penuh)* | **Baik (Paling Stabil Lintas Versi)** |
| **#4** | **`Solidworks-MCP-Server`** (`HarrierPigeon`) | Python 3.10+ (`pywin32` late-bound) | **~70+** | **SW 2022+** *(teruji SW 2025)* | **Cukup Baik (Part, Tree & Import)** |
| **#5** | **`mcp-server-solidworks`** (SolidPilot / `eyfel`) | C# .NET 4.8 REST + Python | **38** (+ Feature Graph IR) | **SW 2026** *(DLL `34.3.2.3`)* | **Tidak Direkomendasikan (Archived)** |
| **#6** | **`SolidworksMCP-TS`** (`vespo92`) | TypeScript / Node.js 20+ (`winax`) | ~30+ (banyak *untested*) | **SW 2021–2025** *(2019–2020 terbatas)* | **Tidak Direkomendasikan (Alpha)** |
| **#7** | **`alisamsam-solidworks-mcp`** | Python 3.10+ (`pywin32`) | **22** | **SW 2023–2025** | **Hanya untuk Belajar / Prototipe** |

---

## 2. Matriks Perbandingan Fitur (Fokus Desain Pabrik Farmasi)

| Fitur / Kapabilitas | #1 `soheil-mp` | #2 `SolidworksMCP-python` | #3 `hjbaard` | #4 `HarrierPigeon` | #5 `eyfel` (Archived) | #6 `TS` (Alpha) | #7 `alisamsam` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Part Modeling (Extrude/Revolve/Sweep/Loft)** | Sangat Lengkap (30+ tool) | Sangat Lengkap | Lengkap | Lengkap (+ Boundary) | Terbatas | Sebagian (Alpha) | Dasar (Extrude/Cut/Fillet/Chamfer) |
| **Sheet Metal (Flange, Hem, Flat Pattern DXF)** | **Ya (7 tool + cut list)** | Ya (flat pattern DXF) | Tidak | Tidak | Tidak | Hanya template VBA | Tidak |
| **Weldments (Frame, Gusset, End Cap, Weld Bead)** | **Ya (2 tool + cut list)** | Tidak fokus | Tidak | Tidak | Tidak | Tidak | Tidak |
| **Surface & Direct Face Edit (Import STEP)** | **Ya (15 tool + recognize)** | Ya (terbatas) | Sebagian (`combine`/`split`) | FeatureWorks (Pro/Prem) | Tidak | Tidak | Tidak |
| **Assembly, Mate & Interference** | **Sangat Lengkap (15 tool + ISO parts + subasm)** | Lengkap (mekanisme U-joint terbukti) | Lengkap (+ `check_motion`, `swept_region`) | Baik (mate + interference) | Tidak fokus | Tidak tervalidasi | Hanya `create_new_assembly` |
| **2D Drawing, BOM, GD&T & Weld Symbol** | **Sangat Lengkap (16 tool + PDF/DXF/DWG)** | **Sangat Lengkap** (package + BOM + GD&T) | Dasar (`make_drawing` A4 PDF/SLDDRW) | Belum ada | Fokus rekonstruksi 2D→3D | Tidak tervalidasi | Tidak ada |
| **Simulation / FEA (Static, Thermal, Buckling)** | **Ya (5 tool)** | Belum (hanya planned) | Tidak | Tidak | Tidak | Tidak | Ada file stub |
| **Verifikasi Geometri Otomatis ("No Fake Success")** | **Sangat Kuat** (rollback otomatis) | **Sangat Kuat** (`verify_model`) | **Sangat Kuat** (volume/mass/bbox) | Baik (mass/face/screenshot) | Idempotency state | Tidak | Tidak |
| **Proteksi Dokumen & Keamanan COM** | **Terbaik** (STA, timeout, dialog handler, read-only user doc) | Baik (circuit breaker, opsional VBA) | Baik (dedicated STA thread, no arbitrary code) | Cukup (state tracker) | Baik (layer terpisah) | Rentan (Node `winax` quirks) | Rendah (`execute_python` bebas) |
| **Bukti Live Test terhadap SolidWorks Asli** | **425/425 live test lulus** | Demo live kompleks (U-joint 294 calls, drawing 58 calls) | **781 unit + integration test** | Test suite live + 46 prompt uji | Archived | Mayoritas belum teruji | Manual dasar |

---

## 3. Analisis Mendalam Cara Kerja Setiap MCP

### #1 — `soheil-mp-solidworks-mcp` *(C# / .NET 10)*
- **Cara Kerja:**
  - Dibangun langsung di atas **C# dan .NET 10** menggunakan **early-bound typed COM interop** (`SolidWorks.Interop.*.dll` dari instalasi SolidWorks lokal). Late binding **dilarang saat compile**, sehingga kesalahan nama method atau jumlah argumen langsung tertangkap saat build — bukan gagal diam-diam di runtime.
  - Seluruh panggilan COM diserialisasi melalui **satu dedicated STA thread** dengan batas waktu (*timeout*). Jika muncul popup/dialog modal SolidWorks, call mengembalikan `DIALOG_BLOCKING` dalam hitungan detik dan agent tetap bisa memeriksa/menjawab via `dialog_list` dan `dialog_respond`.
  - Menerapkan prinsip **"No Fake Success"**: setiap perubahan diverifikasi (identitas feature, error rebuild, perubahan volume/geometri, header file ekspor). Jika feature gagal, otomatis di-**rollback**.
  - **Keamanan dokumen tinggi:** Dokumen milik user bersifat *read-only* kecuali diizinkan (`doc_activate {allowEdit:true}` yang otomatis membuat backup). `vba_run` dimatikan secara default (`SWMCP_VBA=off`).
- **Keunggulan untuk Pabrik Farmasi:**
  - Satu-satunya repo yang **siap pakai untuk ketiga pilar mesin farmasi**:
    1. **Vessel / Tanki Buffer:** `revolve`, `sweep`, `loft`, `shell`, `ref_curve`, `surface`, dan `sim_static` (tekanan/gravitasi/reaksi).
    2. **Skid / Frame / Support:** `weldment_member` (pipe/tube/channel/angle/beam) + `weldment_finish` (trim, end cap, gusset, weld bead) + cut list.
    3. **Panel / Cover / Guarding:** `sheetmetal` (base/edge/miter flange, hem, sketched bend, flatten DXF/DWG).
  - **Drawing & Dokumentasi:** 16 tool drawing termasuk **BOM, hole table, cut-list table, revision table, GD&T, datum, surface finish, weld symbols, dan balloons**, plus `model_export_all` untuk menghasilkan paket rilis (STEP + PDF + flat DXF + BOM).
  - **Assembly Kompleks:** Termasuk *standard ISO hardware* (baut, mur, ring, pin, bearing), pembentukan/pembongkaran subassembly (`asm_structure`), *Pack and Go*, dan deteksi interferensi.
- **Catatan / Keterbatasan:**
  - Status rilis `0.1.0 pre-release` (walau seluruh 425 live test lulus).
  - Membutuhkan **.NET 10 SDK** untuk build dari sumber.
  - Pada sesi yang sangat panjang (ratusan dokumen), SolidWorks melambat — perlu restart SolidWorks sesekali.
  - Screw mate belum didukung (bug API SW 2025), PhotoView 360 sudah dihapus dari SW 2025.
  - `SWMCP_TOOLSETS` dapat dipakai jika klien AI membatasi jumlah tool.

---

### #2 — `SolidworksMCP-python` *(Python 3.13+ / `pywin32`)*
- **Cara Kerja:**
  - Menyediakan **dua antarmuka sekaligus**: (1) library Python `async` (`PyWin32Adapter`) untuk skrip otomasi tanpa AI, dan (2) MCP server (~123–180 tool aktif dengan label dukungan: `stable`, `beta`, `experimental`, `planned`, `deprecated`).
  - Dilengkapi fitur unik **SolidWorks-as-Code** (mencatat seluruh tool call ke SQLite dan mengekspornya kembali menjadi skrip Python yang bisa dijalankan ulang).
  - Mendukung `SOLIDWORKS_MCP_TOOL_MODE=search` untuk memangkas penggunaan token (dari ~76.000 token menjadi hanya ~900 token per turn) dan `SOLIDWORKS_MCP_TOOLSETS` untuk memilih grup tool tertentu.
  - Menangani `verify_model`, *topology ID* persisten pada face, API doc index otomatis, dan demo nyata yang sangat impresif (membangun **U-Joint 8 part + 2 assembly** dalam 294 tool call dan **drawing package lengkap dengan BOM & GD&T** dalam 58 tool call).
- **Kelebihan:**
  - Instalasi paling mudah di ekosistem Python (`uvx solidworks-mcp-python setup`).
  - Sangat baik untuk **parametric drawing package** dan **mekanisme bergerak** pada *filling machine*.
  - Bekerja pada semua lisensi SolidWorks (termasuk Maker), 20 tool bahkan berjalan tanpa SolidWorks menyala.
- **Keterbatasan:**
  - Secara eksplisit **hanya teruji di SolidWorks 2026** (versi lebih lama belum terverifikasi).
  - Tidak memiliki dukungan *weldment* dan *simulation/FEA* sekuat `soheil-mp`.
  - Membutuhkan **Python 3.13+**.

---

### #3 — `SolidWorks-MCP` (`hjbaard`, Python 3.11+)
- **Cara Kerja:**
  - Menggunakan **early binding wajib** melalui `makepy` typelib wrapper (`binding.py`) — langsung memanggil method lewat `dispid` (`InvokeTypes`) sehingga terhindar dari error `DISP_E_MEMBERNOTFOUND`.
  - Semua panggilan COM dijalankan pada **satu dedicated STA thread** (`com_worker.py`) yang dipisahkan dari event loop `asyncio`.
  - Tidak ada tool eksekusi kode bebas (`execute_python` / `vba_run`), sehingga permukaan tool sangat aman dan terprediksi.
  - Setiap operasi selalu menghasilkan sketch yang *fully defined* dan mengembalikan volume, massa, serta *bounding box* untuk dibandingkan dengan hitungan manual.
- **Kelebihan:**
  - **Kompatibilitas versi paling luas & teruji:** dikonfirmasi lulus selftest di **SolidWorks 2020 SP5, 2024 SP5, 2025, 2026, dan 2027 SP0** (bahkan multibahasa: EN, DE, FR, IT, ES, RU, ZH).
  - Punya fitur analisis gerak yang sangat berguna: `check_motion` dan `swept_region` (cocok untuk memastikan clearance lengan/cam pada *filling machine*).
  - Instalasi ringkas via `uvx solidworks-mcp --selftest`.
- **Keterbatasan:**
  - Tidak memiliki *sheet metal*, *weldments*, *configurations*, *FEA/Simulation*, dan kemampuan *drawing* masih dasar (`make_drawing` A4 otomatis).

---

### #4 — `Solidworks-MCP-Server` (`HarrierPigeon`, Python 3.10+)
- **Cara Kerja:**
  - Menghubungkan AI ke SolidWorks melalui `pywin32` dengan **state tracker** per dokumen yang memberi ID stabil (`feat:Boss-Extrude1`, `sketch:Sketch1`, `comp:bracket-1`).
  - Menonjol pada **kesadaran visual & struktur model**: tool `look_at_model` menghasilkan screenshot dengan label face yang cocok dengan `get_faces`, serta `find_face` untuk mencari face secara deskriptif.
  - Menyediakan dukungan `boundary_boss` / `boundary_cut`, `get_feature_tree` / `rename_feature` / `create_feature_folder`, dan **FeatureWorks** (`recognize_features`) untuk mengubah file STEP impor menjadi feature tree parametrik.
- **Kelebihan:**
  - Bagus untuk mengorganisir *design tree* agar mudah dibaca manusia dan mengedit model STEP impor.
  - Mendukung `batch` hingga 25 tool call sekaligus.
- **Keterbatasan:**
  - **Belum mendukung pembuatan drawing 2D**.
  - `hole_wizard` dapat memicu dialog blocking.
  - `recognize_features` membutuhkan lisensi **SolidWorks Professional atau Premium** dan biasanya hanya memulihkan tree secara parsial.
  - Tidak ada *sheet metal*, *weldments*, atau *simulation*.

---

### #5 — `mcp-server-solidworks` *(SolidPilot / `eyfel`)*
- **Cara Kerja:**
  - Arsitektur paling konseptual: AI hanya menghasilkan **Feature Graph IR** (CAD-neutral JSON schema) melalui 1 tool `submit_feature_graph`. Sebuah **Deterministic CAD Compiler** (Python, tanpa LLM) menurunkan IR tersebut menjadi panggilan REST ke **Execution Layer** (C# .NET 4.8) yang satu-satunya menyentuh COM.
  - Sangat hemat token dan dirancang agar tidak tergantung satu AI atau satu software CAD.
- **Keterbatasan Fatal:**
  - **Repository sudah diarsipkan (archived)** — pengembangan open-source dihentikan dan berpindah ke versi komersial (closed beta).
  - Lisensi **AGPL v3.0** (ketat jika nanti diintegrasikan ke software internal/komersial).
  - DLL interop merujuk ke versi `34.3.2.3` (SW 2026) dan perlu disalin/disesuaikan manual di `SolidworksExecution.exe.config`.

---

### #6 — `SolidworksMCP-TS` (`vespo92`, TypeScript / Node.js 20+)
- **Cara Kerja:**
  - Mengatasi keterbatasan jembatan COM Node.js (`winax`) yang sering gagal saat method SolidWorks memiliki 13+ parameter (seperti `FeatureExtrusion3`).
  - Memakai **Feature Complexity Analyzer**: operasi sederhana (≤12 parameter) dikirim via direct COM `winax`; operasi kompleks (≥13 parameter) diubah menjadi skrip **VBA macro** lalu dijalankan oleh SolidWorks.
- **Keterbatasan:**
  - Status **Alpha / Eksperimental**: mayoritas tool drawing, export, analysis, dan macro **belum tervalidasi pada SolidWorks asli** (hanya mock/unit test).
  - `winax` harus di-compile native di tiap PC Windows (rentan gagal pada VS BuildTools / Windows 11 terbaru).
  - Tidak memiliki CI integration test.

---

### #7 — `alisamsam-solidworks-mcp` *(Python 3.10+)*
- **Cara Kerja:**
  - Implementasi MCP sederhana dengan 22 tool dasar (koneksi, dokumen, sketch 2D dasar, extrude/cut/fillet/chamfer, list feature, `set_units`).
  - Memiliki fallback chain khusus untuk SW 2025 (`FeatureExtrusion3` → `FeatureExtrusion2` → `FeatureBossSimple`) dan auto-detect lokasi SolidWorks lewat Windows Registry.
  - Menyertakan `execute_python` untuk menjalankan kode Python bebas di konteks SolidWorks.
- **Keterbatasan:**
  - Tidak mendukung *revolve*, *sweep*, *loft*, *sheet metal*, *weldment*, *assembly mates*, *drawing*, *BOM*, maupun *verifikasi geometri*.
  - Risiko keamanan & error lebih tinggi karena mengandalkan `execute_python` untuk hampir semua operasi lanjutan.

---

## 4. Spesifikasi & Persyaratan Versi SolidWorks

Hal-hal penting terkait versi SolidWorks yang ditemukan di seluruh repository:

1. **Kompatibilitas Versi SolidWorks yang Teruji:**
   - **SW 2026:** Paling banyak didukung repo generasi baru (`SolidworksMCP-python`, `hjbaard`, `eyfel`, serta registry `soheil-mp`).
   - **SW 2025:** Teruji penuh oleh **`soheil-mp` (SP1.2)**, **`hjbaard`**, **`HarrierPigeon`**, **`TS`**, dan **`alisamsam`**.
   - **SW 2023–2024:** Didukung oleh `soheil-mp` (perlu uji/build lokal), `hjbaard`, `HarrierPigeon`, `TS`, dan `alisamsam`.
   - **SW 2020–2022:** Paling aman menggunakan **`hjbaard/SolidWorks-MCP`** (2020 SP5+) atau `HarrierPigeon` (2022+).
   - **SW 2019 atau lebih lama:** Sebagian besar **tidak direkomendasikan** (format nomor versi berbeda `27.x`, perbedaan signature API).

2. **Peringatan Kritis untuk SolidWorks 2025+ (Y-Up vs Z-Up):**
   - Mulai SolidWorks 2025, part baru bisa dibuat dengan orientasi **Z-up**. Baik `soheil-mp` maupun `hjbaard` secara default mengasumsikan **Y-up (Top Plane = XZ)**. Pastikan template `.prtdot` default Anda menggunakan **Y-up** agar tidak ditolak atau menghasilkan orientasi terbalik.

3. **Kebutuhan Lisensi SolidWorks (Standard vs Professional vs Premium):**
   - **Standard:** Cukup untuk hampir semua fitur modeling, sketch, sheet metal, weldment, assembly, dan drawing di `soheil-mp`, `SolidworksMCP-python`, dan `hjbaard`.
   - **Professional / Premium:** Dibutuhkan jika ingin menggunakan **FeatureWorks** (`recognize_features` pada `HarrierPigeon` / `soheil-mp`), **Toolbox** otomatis, atau **Simulation (FEA)** lanjutan.
   - **Performance Option:** Pada `hjbaard`, disarankan mematikan *Enhanced graphics performance* jika mengalami pelambatan atau drawing tanpa dimensi setelah banyak call.

4. **Catatan Keamanan & Hak Akses Windows:**
   - Seluruh MCP ini **hanya berjalan di Windows 10/11** karena bergantung pada COM API.
   - SolidWorks dan MCP client (Claude Desktop / Claude Code / VS Code) harus berjalan pada **level privilege yang sama** (jangan satu Admin, satu non-Admin).

---

## 5. Rekomendasi Khusus untuk Desain Pabrik Farmasi

Untuk kebutuhan masa depan Anda (**tanki buffer, filling machine, skid/frame, guarding, dan komponen pabrik farmasi lainnya**), berikut rekomendasi praktisnya:

### Pilihan Utama: `soheil-mp-solidworks-mcp` (#1)
Gunakan ini sebagai fondasi utama karena cakupan **end-to-end engineering**-nya jauh melampaui repo lain:
- **Tanki Buffer (Buffer Tank / Mixing Vessel):**
  - Shell silinder, *torispherical/dished head*, nozzle, manhole, dan jaket pendingin dapat dibuat dengan `revolve`, `sweep`, `loft`, `shell`, dan `ref_curve`.
  - Dapat langsung dicek kekuatannya terhadap tekanan hidrostatik/internal & gravitasi dengan `sim_static`.
- **Skid & Frame (SS304 / SS316L):**
  - Gunakan toolset `weldments` untuk rangka pipa/hollow section, gusset, end cap, dan weld bead lengkap dengan **cut list**.
- **Cover, Guarding & Control Box (Filling Machine):**
  - Gunakan toolset `sheetmetal` untuk membuat tekukan, hem, dan langsung mengekspor **flat pattern DXF** ke mesin laser cutting.
- **Dokumentasi & Manufaktur:**
  - Gunakan toolset `drawing` + `model_export_all` untuk merilis paket lengkap: **STEP + PDF Drawing (GD&T, simbol las, balon, BOM) + DXF Sheet Metal**.

### Pilihan Pendamping / Alternatif: `SolidworksMCP-python` (#2)
Sangat layak dipertimbangkan jika:
- Anda menggunakan **SolidWorks 2026** dan lebih nyaman mengembangkan/memodifikasi kode dengan **Python** dibanding C# (.NET 10).
- Anda ingin menggunakan fitur **SolidWorks-as-Code** untuk menyimpan alur desain parametrik (misalnya generator tanki buffer ukuran 100L / 500L / 1000L) menjadi skrip Python yang bisa dijalankan ulang tanpa AI.
- Anda ingin menghemat token AI menggunakan `SOLIDWORKS_MCP_TOOL_MODE=search`.

### Catatan Realistis untuk Industri Farmasi (GMP / ASME BPE)
Tidak ada satu pun MCP di atas yang sudah memiliki **library sanitasi farmasi** bawaan (seperti *Tri-Clamp ferrule*, *DIN 11850*, *SMS union*, *sanitary diaphragm valve*, atau modul *SolidWorks Routing* untuk piping). Oleh karena itu, praktik terbaik untuk project **`aito3d`** Anda nanti adalah:
1. Cek dulu **versi SolidWorks & SDK** yang terpasang di PC Anda (`.NET 10 SDK` untuk `soheil-mp` atau `Python 3.13 + uv` untuk `SolidworksMCP-python`).
2. Siapkan folder template & **library komponen standar farmasi** (`.sldprt` / *configured parts* untuk Tri-Clamp, manhole, kaki *leveling pad*, motor/gearbox, nozzle) agar MCP cukup meng-**insert dan mate** komponen standar tersebut ke tanki/mesin.
3. Mulai dari **satu workflow uji coba sederhana** (misal: tanki buffer silinder vertikal 100L dengan nozzle inlet/outlet + 3 kaki penyangga + drawing BOM) untuk memvalidasi kestabilan versi SolidWorks Anda.
