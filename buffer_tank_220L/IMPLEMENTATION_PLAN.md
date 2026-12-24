# Implementation Plan — 220L Pharmaceutical Grade Stainless Steel Reactor / Mixing Tank

> **Status:** Menunggu review pengguna sebelum eksekusi di **SOLIDWORKS 2022 SP5.0**
> **Folder Project:** `c:\Rivaldi\aito3d\buffer_tank_220L\`
> **Referensi Gambar:** `220L PHARMACEUTICAL GRADE STAINLESS STEEL REACTOR` (`SECTION A-A`)
> **MCP & Skill:** `hjbaard/SolidWorks-MCP` v0.22.1 + `solidworks-engineering-rules` + `cad-dfm-engineering` + `solidworks-drawing-gdt`

---

## 1. Keputusan Desain (Hasil `/grill-me`)

| Aspek | Keputusan Final |
| :--- | :--- |
| **Deliverable Assembly** | **2 sub-assembly terpisah** (`Mixing_Tank.sldasm` & `Homogenizer.sldasm`) + **1 Master Assembly** (`Reactor_220L_Master.sldasm`), termasuk instrumen lengkap & katup XV-106 |
| **Stack Ketebalan Dinding** | Inner Shell SS316L = **4 mm** (`ID 610 → OD 618`), Jacket Space = **44 mm**, Jacket Wall SS304 = **3 mm** (`OD 712`), Insulation = **47 mm** (solid part terpisah), Cladding SS304 = **2 mm** (**`OD tepat 810 mm`**) |
| **Baffle Internal** | **4 baffle plates** (`50 × 4 × 680 mm`), offset sanitasi **`15 mm`** dari dinding dalam (untuk CIP) dengan bracket standoff |
| **Kaki Penyangga** | **4 kaki pipa `Ø50.8 mm`** (`t = 3 mm`) dengan **adjustable leveling foot pad `Ø90 mm`**, clearance lantai ke dasar bottom cladding **`~450 mm`** |
| **Homogenizer Drive** | **Motor NEMA 34** (`86 × 86 mm`) + **Planetary Gearbox** untuk output **`40 RPM`** pada impeler homogenizer |
| **Homogenizer Wetted Parts** | Sanitary lantern/seal housing + flange baut `Ø200 mm`, poros SS316L `Ø28 mm × ~920 mm`, **Stator-Rotor Head `Ø130 mm`** (slot vertikal stator + bilah rotor internal) di **`~160 mm`** di atas dasar inner head |
| **Nozzle & Instrumen** | Standar **Tri-Clamp sanitasi** (Inlet DN40, J-in/J-out DN40, Discharge DN50, CIP/pH/Temp/Level DN25), **Manway/Sight Glass Ø150 mm** miring kiri atas, dan **Katup XV-106** tipe **Sanitary Diaphragm Valve** |

---

## 2. Sistem Koordinat Master & Verifikasi Geometri Vessel

- **Sumbu utama tangki:** Sumbu **World `Y`** (`X = 0, Z = 0`), **Lantai = `Y = 0`**.
- **Straight Shell (`H = 800 mm`):**
  - Tangent line bawah: **`Y_bot = 670.0 mm`**
  - Tangent line atas: **`Y_top = 1470.0 mm`**
- **ASME Torispherical Head (F&D):** `ID = 610 mm`, `CR = 610 mm`, `KR = 61 mm` → kedalaman dalam head = **`118.2 mm`**.
- **Verifikasi Volume Tangki:**
  - Volume silinder (`ID 610 × 800 mm`): **`233.8 L`**
  - Volume 2× head F&D (`2 × 19.2 L`): **`~38.5 L`**
  - Total volume kotor (*brim volume*): **`~272.2 L`** → **Kapasitas kerja ~81% = `220 L`** ✅

### Tabel Stack Radial & Posisi Apex (`mm`)

| Lapisan | Offset Radial | `r_tan` (mm) | `OD` (mm) | Apex Bawah (`Y`) | Apex Atas (`Y`) | Material SolidWorks |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| Inner Shell — Dalam | `0` | 305 | **610** | 551.8 | 1588.2 | — |
| Inner Shell — Luar | `+4` | 309 | **618** | 547.8 | 1592.2 | `AISI 316L Stainless Steel` |
| Jacket Space (fluida) | `+4 → +48` | — | — | *(rongga 44 mm)* | *(rongga 44 mm)* | — |
| Jacket Wall — Dalam | `+48` | 353 | **706** | 503.8 | 1636.2 | — |
| Jacket Wall — Luar | `+51` | 356 | **712** | 500.8 | 1639.2 | `AISI 304` |
| Insulation Layer | `+51 → +98` | 403 | **806** | 453.8 | 1686.2 | Custom `Mineral Wool` (`100 kg/m³`) |
| Outer Cladding | `+98 → +100` | 405 | **810** | **451.8** | **1688.2** | `AISI 304` |

*(Catatan: Jacket & Insulation mencakup seluruh bagian silinder + head bawah dan berhenti/tertutup rapi di sekitar bahu head atas sesuai gambar `SECTION A-A`, sehingga nozzle instrumen atas menembus inner shell dengan collar sanitasi.)*

---

## 3. Struktur Folder & Daftar Assembly

```text
c:\Rivaldi\aito3d\buffer_tank_220L\
├── IMPLEMENTATION_PLAN.md
├── Reactor_220L_Master.sldasm      ← Master Assembly (gabungan Sub-1 + Sub-2)
├── Mixing_Tank.sldasm              ← Sub-Assembly 1 (20+ instance komponen)
├── Homogenizer.sldasm              ← Sub-Assembly 2 (5 komponen detail)
├── parts\
│   ├── 01_Inner_Shell_SS316L.sldprt
│   ├── 02_Jacket_Wall_SS304.sldprt
│   ├── 03_Insulation_Layer.sldprt
│   ├── 04_Outer_Cladding_SS304.sldprt
│   ├── 05_Baffle_Plate.sldprt
│   ├── 06_Support_Leg.sldprt
│   ├── 07_Nozzle_TriClamp_DN40.sldprt
│   ├── 08_Nozzle_TriClamp_DN25.sldprt
│   ├── 09_Manway_SightGlass_DN150.sldprt
│   ├── 10_CIP_Spray_Ball.sldprt
│   ├── 11_Instrument_Transmitter.sldprt
│   ├── 12_Pressure_Gauge_Assembly.sldprt
│   ├── 13_Discharge_Valve_XV106.sldprt
│   ├── 14_Homogenizer_Flange_Lantern.sldprt
│   ├── 15_Planetary_Gearbox_NEMA34.sldprt
│   ├── 16_Motor_NEMA34.sldprt
│   ├── 17_Homogenizer_Shaft.sldprt
│   └── 18_Stator_Rotor_Head.sldprt
└── screenshots\
```

---

## 4. Spesifikasi Detail Tiap Part (18 Part)

### A. Sub-Assembly 1: `Mixing_Tank.sldasm`

| No | File Part | Qty | Dimensi Kunci & Fitur Detail Tinggi | Material |
| :---: | :--- | :---: | :--- | :--- |
| 01 | `01_Inner_Shell_SS316L.sldprt` | 1 | Revolved ASME F&D top+bottom + straight shell `ID 610 × H 800 × t 4`. Bukaan atas `Ø160` (leher flange homogenizer) + bukaan bawah `Ø50.8` (discharge). | AISI 316L |
| 02 | `02_Jacket_Wall_SS304.sldprt` | 1 | Revolved `ID 706 × OD 712 × t 3`, menutup bottom head & straight shell hingga `Y = 1470` dengan penutup annulus atas menyambung ke OD inner shell (`Ø618`), bukaan bawah `Ø50.8` untuk leher discharge. | AISI 304 |
| 03 | `03_Insulation_Layer.sldprt` | 1 | Revolved `ID 712 × OD 806 × t 47` mengikuti kontur luar jacket (termasuk bukaan bawah `Ø50.8` dan penutup bahu atas). | Mineral Wool (100 kg/m³) |
| 04 | `04_Outer_Cladding_SS304.sldprt` | 1 | Revolved **`ID 806 × OD 810 × t 2`**, meliputi bottom head, straight shell, dan crown cap atas hingga bukaan homogenizer + ring penutup. | AISI 304 |
| 05 | `05_Baffle_Plate.sldprt` | 4 | Plat **`50 × 4 × 680 mm`** dengan sudut atas/bawah chamfer/rounded + 2 bracket standoff **`15 mm`** untuk celah CIP bersih. | AISI 316L |
| 06 | `06_Support_Leg.sldprt` | 4 | Pipa **`Ø50.8 mm × ~560 mm`**, pad las lengkung atas ke cladding, stem ulir `M20` + mur pengunci + **foot pad leveling `Ø90 mm`** rata di lantai `Y = 0`. | AISI 304 |
| 07 | `07_Nozzle_TriClamp_DN40.sldprt` | 3 | Ferrule sanitasi **`ID Ø34.8 / OD Ø38.1`** + bibir **Tri-Clamp `Ø50.5 mm`** (dipakai untuk `Inlet`, `J-in`, `J-out`). | AISI 316L |
| 08 | `08_Nozzle_TriClamp_DN25.sldprt` | 4 | Ferrule sanitasi **`ID Ø22.2 / OD Ø25.4`** + bibir **Tri-Clamp `Ø50.5 mm`** (dipakai untuk `CIP`, `pH`, `Temp`, `Level`). | AISI 316L |
| 09 | `09_Manway_SightGlass_DN150.sldprt` | 1 | Leher `Ø150 × 85 mm`, flange bawah & atas `Ø210 mm`, **6 baut klem**, engsel samping, serta piringan kaca pengintip (*borosilicate glass*). | AISI 316L + Glass |
| 10 | `10_CIP_Spray_Ball.sldprt` | 1 | Pipa stem `Ø25.4 × 180 mm` + **bola spray sanitasi `Ø38 mm`** dengan pola lubang radial/slot CIP. | AISI 316L |
| 11 | `11_Instrument_Transmitter.sldprt` | 3 | Probe sensor **`Ø12 × 120 mm`** + collar Tri-Clamp `Ø50.5` + housing transmitter silinder/miring `Ø68 mm` dengan bezel display & cable gland `M16`. | AISI 316L / 304 |
| 12 | `12_Pressure_Gauge_Assembly.sldprt` | 1 | Stem vertical `Ø14 × 70 mm` + Tri-Clamp adaptor + bodi dial gauge **`Ø80 × 32 mm`** dengan bezel depan & kaca penutup. | AISI 304 |
| 13 | `13_Discharge_Valve_XV106.sldprt` | 1 | **DN50 (2") Sanitary Diaphragm Valve**: pipa leher vertikal dari bottom head + 2 ujung Tri-Clamp `Ø64 mm` + body weir tempa + bonnet flange 4 baut + **aktuator/handwheel `Ø100 mm`** dengan indikator posisi. | AISI 316L |

### B. Sub-Assembly 2: `Homogenizer.sldasm`

| No | File Part | Qty | Dimensi Kunci & Fitur Detail Tinggi | Material |
| :---: | :--- | :---: | :--- | :--- |
| 14 | `14_Homogenizer_Flange_Lantern.sldprt` | 1 | Flange dasar **`Ø200 × 16 mm`** (**8 lubang baut M10** pada PCD `Ø170`) + rumah seal mekanis (`Ø110 mm`) + **lantern frame** terbuka dengan 2 jendela inspeksi/coupling samping + plat adaptor atas `100 × 100 × 12 mm` (pola baut NEMA 34). | AISI 304 / 316L |
| 15 | `15_Planetary_Gearbox_NEMA34.sldprt` | 1 | **Inline Planetary Reducer NEMA 34** (`90 × 90 × 95 mm`, sudut chamfer, flange output `Ø80` pilot + 4 lubang baut `69.6 mm` square pitch, housing stage planet silinder berundak + adaptor input belakang) — rasio reduksi untuk menghasilkan **`40 RPM`**. | Anodized Aluminum / Steel |
| 16 | `16_Motor_NEMA34.sldprt` | 1 | **Motor NEMA 34** asli (`86 × 86 × 125 mm`): flange depan dengan pilot `Ø73 mm` & **4 lubang baut `Ø6.5 mm` pitch `69.6 × 69.6 mm`**, bodi laminasi dengan alur/rusuk sudut, rear encoder cap `Ø86 × 28 mm`, dan konektor kabel samping/belakang. | Steel / Aluminum |
| 17 | `17_Homogenizer_Shaft.sldprt` | 1 | Poros **`Ø28 mm × 920 mm`** SS316L dengan collar coupling atas (`Ø42 mm`), alur pasak (keyway), dan bahu step bawah untuk dudukan stator-rotor head. | AISI 316L |
| 18 | `18_Stator_Rotor_Head.sldprt` | 1 | **High-Shear Stator-Rotor Head `Ø130 × 85 mm`**: hub atas dengan 4 tiang/strut penyangga ke **sangkar stator `Ø130 mm`** memiliki **12 slot vertikal (*shear slots*)** + **rotor 4 bilah internal** dengan celah presisi. | AISI 316L |

---

## 5. Peta Tata Letak Azimuth (Anti-Tabrakan)

| Komponen | Sudut Azimuth (dari `+X`, CCW di bidang XZ) | Posisi Radial / Ketinggian |
| :--- | :---: | :--- |
| **Homogenizer (Sub-2)** | Pusat `(0, Y, 0)` | Flange base duduk di `Y = 1688 mm`; Stator-Rotor Head di `Y ≈ 710 mm` (`~158 mm` di atas inner apex `551.8`) |
| **4× Baffle Plates** | `0°`, `90°`, `180°`, `270°` | `r = 240..290 mm` (`15 mm` gap dari `r = 305`), `Y = 730..1410 mm` |
| **4× Support Legs** | `45°`, `135°`, `225°`, `315°` | `r = 385 mm` *(terhindar dari baffle & nozzle!)*, foot pad di `Y = 0` |
| **Manway / Sight Glass Ø150** | `180°` (kiri depan) | Miring `~22°` di top head |
| **Pressure / Sight Gauge** | `15°` | Top head sisi kanan dalam |
| **CIP Spray Ball (DN25)** | `-20°` | Top head sisi kanan, bola menggantung di `Y ≈ 1490 mm` |
| **pH Transmitter (DN25)** | `35°` | Top head sisi kanan tengah |
| **Temp Transmitter (DN25)** | `55°` | Top head sisi kanan luar |
| **Level Transmitter (DN25)** | `-45°` | Top head sisi kanan belakang |
| **Inlet Nozzle (DN40)** | `0°` (kanan) | Miring pada bahu top head (`~30°`) |
| **Jacket Outlet `J-out` (DN40)** | `0°` (kanan) & `180°` (kiri) | `Y = 1380 mm` (atas jacket straight shell) |
| **Jacket Inlet `J-in` (DN40)** | `0°` (kanan) & `180°` (kiri) | `Y = 760 mm` (bawah jacket straight shell) |
| **Discharge Valve XV-106 (DN50)** | Pusat `(0, Y, 0)` | Di bawah bottom apex `Y = 551.8 → ~200 mm` |

---

## 6. Tahapan Eksekusi & Verifikasi

1. **Phase 1 — Vessel Shell Stack:** Generate titik exact kurva ASME F&D (`n=10` segmen/lengkungan) lalu bangun part `01` s/d `04`, cek volume inner shell (`~272 L` kotor).
2. **Phase 2 — Internals & Legs:** Bangun `05_Baffle_Plate` dan `06_Support_Leg` (cek tinggi total kaki agar foot pad pas di `Y = 0`).
3. **Phase 3 — Nozzles, Instrumen & Katup XV-106:** Bangun `07` s/d `13` (dengan detailing tinggi: baut flange, layar transmitter, slot spray ball, handwheel/bonnet diaphragm valve).
4. **Phase 4 — Sub-Assembly `Mixing_Tank.sldasm`:** Rakit seluruh komponen tanki, jalankan `check_interference`, simpan `.sldasm`, ambil screenshot iso + section/cut-away view (opsional via suppress cladding sementara atau view dalam).
5. **Phase 5 — Sub-Assembly `Homogenizer.sldasm`:** Bangun `14` s/d `18` (NEMA 34 + Planetary Gearbox 40 RPM + Lantern + Shaft + Stator-Rotor Ø130 mm), rakit ke `Homogenizer.sldasm`, cek interferensi, simpan, dan screenshot!
6. **Phase 6 — Master Assembly `Reactor_220L_Master.sldasm`:** Gabungkan `Mixing_Tank.sldasm` + `Homogenizer.sldasm`, jalankan `check_interference` akhir, verifikasi `get_assembly_bounding_box` & massa total, lalu ambil **4 screenshot multi-view** (`iso`, `front`, `right`, `top/detail`).

---

## 7. Catatan Asumsi Teknik (Mohon Dikonfirmasi saat Review)

1. **Rasio Gearbox NEMA 34 (`40 RPM`):**
   - Motor NEMA 34 umumnya beroperasi di rentang `600–3000 RPM` (stepper/servo). Untuk contoh output **`40 RPM`**, rasio reduksi tipikal berada di kisaran **`15:1` (dari 600 RPM)** hingga **`30:1`–`50:1` (dari 1200–2000 RPM)**. Bodi gearbox **`90 × 90 × 95 mm`** merepresentasikan *2-stage planetary reducer* NEMA 34 standar. Jika kamu punya **kode rasio atau panjang gearbox pasti**, tinggal sebutkan.
2. **Panjang Poros Homogenizer:**
   - Dari flange lantern (`Y = 1688 mm`) hingga pusat Stator-Rotor Head (`Y = 710 mm`) ≈ `978 mm` (termasuk dudukan kopling atas). Akan dikunci tepat di assembly agar clearance dasar Stator-Rotor ke inner bottom head `≈ 115–160 mm`.
3. **Bentuk Tampilan Cutaway vs Utuh:**
   - Karena `03_Insulation_Layer` dan `04_Outer_Cladding` membungkus seluruh tangki, di file `.sldasm` aslinya semua lapisan terpasang utuh. Untuk memverifikasi bagian dalam (baffle + stator-rotor + spray ball), saya bisa mengambil screenshot tambahan dengan **cladding/insulasi/jacket disembunyikan/di-suppress sementara** tanpa merusak assembly akhir.
4. **Database Material SolidWorks:**
   - `AISI 316L Stainless Steel` dan `AISI 304` tersedia di database SolidWorks; untuk **Mineral Wool** akan dibuat material custom dengan densitas `100 kg/m³`.
5. **Keterbatasan `hjbaard/SolidWorks-MCP`:**
   - Tidak ada tool fillet las kosmetik otomatis penuh pada kurva revolved multi-segmen, sehingga fokus utama adalah **akurasi dimensi, detail geometris penuh (baut, flange, sirip, slot stator, diaphragm valve), kebersihan tree, dan verifikasi bebas interferensi**.
