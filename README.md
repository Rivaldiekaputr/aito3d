# aito3d — AI-Assisted SolidWorks CAD & MCP Benchmarks

Proyek desain mekanik dan otomasi **SOLIDWORKS** berbantuan AI (*Model Context Protocol / MCP*) untuk peralatan pabrik farmasi — mulai dari tangki mixing berjaket ganda, sistem *powder dosing* otomatis, tangki penyimpanan mobile, hingga komponen mekanis presisi.

---

## Ringkasan Proyek CAD

| Folder | Proyek | Spesifikasi Utama | File Utama |
| :--- | :--- | :--- | :--- |
| **`buffer_tank_220L/`** | **220L Pharmaceutical Reactor & Powder Dosing Skid** | Tangki double-jacket `ID Ø650 / OD Ø825 mm` (SS316L + SS304 + isolasi), Homogenizer tengah, Manhole `DN250`, Powder Inlet `DN150`, Weigh Hopper `WT-101` (`ID Ø460 / OD Ø492`) + 4× Load-Cell Hanger, 4× Screw Auger Feeder paralel (`NEMA 23`), Pneumatic Gate, Flexible Bellows, Drain Valve `XV-106`, & Control Cabinet | [`Reactor_220L_Master_v4.SLDASM`](buffer_tank_220L/Reactor_220L_Master_v4.SLDASM)<br>[`Mixing_Tank_v2.SLDASM`](buffer_tank_220L/Mixing_Tank_v2.SLDASM)<br>[`Mixing_Tank_v2.STEP`](buffer_tank_220L/Mixing_Tank_v2.STEP) |
| **`buffer_tank_100L/`** | **100L Double Jacket Mixing Tank** | Tangki skala 100L: Inner Shell SS316L `ID Ø500 / OD Ø506`, `H_s=500`, `H_h=150`, Jacket gap `25 mm`, Isolasi `40 mm`, Cladding `OD Ø645,0 mm`, 4× Baffle CIP, 4× Support Leg, Manhole `DN150`, 12× Baut M12 | [`Mixing_Tank_100L.SLDASM`](buffer_tank_100L/Mixing_Tank_100L.SLDASM)<br>[`Mixing_Tank_100L.STEP`](buffer_tank_100L/Mixing_Tank_100L.STEP) |
| **`mobile_tank_90kg/`** | **90 kg (~100L) Mobile Single-Wall Storage Tank** | Single-wall SS316L `t=3 mm` (`ID Ø450 / OD Ø456`, `H_s=650`, head dish `75 mm`), Manway sanitari `Ø300` + crossbar/handwheel, 3× port Tri-Clamp 1", Troli SS304 + 4× Caster Wheel rem `Ø100`, Handle dorong `540 mm`, Valve `DN25`, & Selang fleksibel `Ø32` | [`Mobile_Tank_90kg.SLDASM`](mobile_tank_90kg/Mobile_Tank_90kg.SLDASM)<br>[`Mobile_Tank_90kg.STEP`](mobile_tank_90kg/Mobile_Tank_90kg.STEP) |
| **`adjustable_bearing/`** | **Adjustable Bearing Assembly** | Latihan desain mekanis 9 part BOM (`Base Plate`, `Bearing Body`, `Spur Wheel` 24T M8, `Bearing`, `Post`, `Shaft`, `ISO 4017` M6/M12, `Key 8×7×45`) | [`Adjustable_Bearing.SLDASM`](adjustable_bearing/Adjustable_Bearing.SLDASM) |

### Preview Hasil Render QC

| 220L Reactor Master Skid (`v4`) | 100L Double Jacket Mixing Tank | 90kg Mobile Single-Wall Tank |
| :---: | :---: | :---: |
| ![220L Reactor Master](buffer_tank_220L/screenshots/QC_WT101_460_iso.png) | ![100L Mixing Tank](buffer_tank_100L/screenshots/QC_Tank100L_iso.png) | ![90kg Mobile Tank](mobile_tank_90kg/screenshots/QC_Mobile90kg_iso.png) |

---

## Riset & Benchmark SolidWorks MCP (`references/`)

Repo ini juga mendokumentasikan pengujian langsung beberapa **SolidWorks MCP Server** di **SOLIDWORKS 2022 SP5.0** dan **SOLIDWORKS 2024 SP2.0**:

| Dokumen | Isi |
| :--- | :--- |
| [**`SOLIDWORKS_MCP_COMPARISON.md`**](references/SOLIDWORKS_MCP_COMPARISON.md) | Analisis & ranking **7 SolidWorks MCP Server** (`soheil-mp`, `SolidworksMCP-python`, `hjbaard`, `HarrierPigeon`, `eyfel`, `vespo92`, `alisamsam`) |
| [**`SOHEIL_MP_SOLIDWORKS_MCP_TEST_REPORT.md`**](references/SOHEIL_MP_SOLIDWORKS_MCP_TEST_REPORT.md) | Laporan uji & katalog **161 tool (15 toolset)** `soheil-mp/solidworks-mcp` (`v0.1.0`, C# / .NET 10) di **SW 2024 SP2.0** — **stack utama** |
| [**`HJBAARD_SOLIDWORKS_MCP_TOOLS.md`**](references/HJBAARD_SOLIDWORKS_MCP_TOOLS.md) | Katalog **88 tool** `hjbaard/SolidWorks-MCP` (`v0.22.1`, Python early-bound `makepy`) di **SW 2022 SP5.0** |
| [**`SOLIDWORKS_MCP_PYTHON_TEST_REPORT.md`**](references/SOLIDWORKS_MCP_PYTHON_TEST_REPORT.md) | Benchmark durasi & kendala `andrewbartels1/SolidworksMCP-python` (`v2.2.0`) di **SW 2022 SP5.0** |
| [**`SOLIDWORKS_MCP_PYTHON_TOOLS.md`**](references/SOLIDWORKS_MCP_PYTHON_TOOLS.md) | Katalog **197 tool** `SolidworksMCP-python` |
| [**`sw2022_selftest.md`**](references/sw2022_selftest.md) | Hasil selftest `SolidworksMCP-python` pada SW 2022 (4/4 area, 13/13 cek lulus) |

---

## Struktur Direktori

```text
aito3d/
├── adjustable_bearing/       # Assembly Adjustable Bearing (9 part + screenshots)
├── buffer_tank_220L/         # Master Skid 220L, Mixing_Tank_v2, Auger_v2, Frame, Drawings
├── buffer_tank_100L/         # Tangki Double Jacket 100L (SLDPRT, SLDASM, STEP, screenshots)
├── mobile_tank_90kg/         # Tangki Single-Wall Mobile 90kg + Troli (SLDPRT, SLDASM, STEP)
└── references/               # Laporan benchmark MCP, katalog tool, config JSON, script & skills
    ├── skills/               # Draft skill QC & panduan MCP (cad-assembly-qc-rules, dll.)
    ├── fix_sw2024_typelib.ps1# Script perbaikan TypeLib registry SW 2024
    └── mcp_config.*.json     # Template konfigurasi MCP
```

*(Catatan: repo pihak ketiga hasil clone dan hasil compile `.NET` di dalam `references/` dikecualikan melalui [`.gitignore`](.gitignore).)*

---

## Lingkungan & Cara Menjalankan (`soheil-mp` + SW 2024)

- **CAD:** SOLIDWORKS 2024 SP2.0 (`32.2.0`, template Y-up `MMGS`)
- **Runtime:** [.NET 10 SDK](https://dotnet.microsoft.com/download) (`10.0.405+`)
- **MCP Server:** [`soheil-mp/solidworks-mcp`](https://github.com/soheil-mp/solidworks-mcp) dengan env:
  - `SWMCP_VBA=off`
  - `SWMCP_WRITE_ROOTS=c:\Rivaldi\aito3d`
- **QC Rules:** Gunakan [`references/skills/cad-assembly-qc-rules/SKILL.md`](references/skills/cad-assembly-qc-rules/SKILL.md) sebelum memfinalisasi assembly (cek `asm_interference`, cek numerik coaxial `|ΔX|, |ΔZ| ≤ 0,1 mm`, cek *flush contact*, dan inspeksi *close-up* multi-view).
