# Dokumentasi Lengkap `hjbaard/SolidWorks-MCP` (88 Tool)

> **Status Teruji:** **15/15 selftest LULUS** pada **SOLIDWORKS 2022 SP5.0 (`30.5.0`, template Y-up, English)** — telah dipakai langsung membangun proyek `Adjustable_Bearing` dan `Reactor_220L_Master_v1..v4`.  
> Paket PyPI: `solidworks-mcp` (`v0.22.1`) · Lokasi repo lokal: [SolidWorks-MCP](./SolidWorks-MCP)

---

## 1. Cara Kerja & Arsitektur

`hjbaard/SolidWorks-MCP` adalah server MCP Python (`stdio`) yang dirancang agar AI bisa memodelkan part/assembly parametrik dan **memverifikasi hasilnya sendiri** melalui pengukuran volume, massa, dan *bounding box*.

```text
src/solidworks_mcp/
  binding.py     → Early-binding wajib via makepy typelib wrapper (InvokeTypes by dispid)
  com_worker.py  → 1 dedicated STA thread (semua panggilan COM diserialisasi)
  session.py     → Operasi SolidWorks (harus berjalan di COM thread)
  server.py      → Registrasi 88 FastMCP tools
  constants.py   → Enum terverifikasi dari typelib lokal
  units.py       → Konversi otomatis mm ↔ meter dan deg ↔ radian
  errors.py      → SolidWorksError → respons {ok: false, error}
```

**Dua ciri arsitektur utama:**
1. **Early binding wajib (`makepy`):** Menghindari error `DISP_E_MEMBERNOTFOUND` yang sering muncul pada *late binding*.
2. **Fail loud & tanpa eksekusi kode bebas:** Tidak ada tool `execute_python` / `run_vba`. Setiap kegagalan mengembalikan `{ok: false, error}` alih-alih diam-diam menghasilkan geometri salah.
3. **Sketch otomatis *fully defined*:** Setiap primitive/profil memberi dimensi dari origin dan mengembalikan nama dimensi berdasarkan peran (mis. `width@Sketch1`, `D1@HousingBlock`) sehingga tetap parametrik.

---

## 2. Daftar Lengkap 88 Tool

### A. Status & Dokumen (7)
- `get_status` — Cek koneksi SolidWorks, revisi, versi server, dan dokumen aktif.
- `new_part` — Buat dokumen `.sldprt` kosong baru.
- `open_part(path)` — Buka `.sldprt`, atau impor **STEP / IGES / Parasolid**.
- `save_part(path)` — Simpan `.sldprt` aktif.
- `close_part(save)` — Tutup part/assembly aktif (tidak menyimpan otomatis).
- `list_documents` — Daftar semua dokumen yang sedang terbuka (termasuk status *modified*).
- `activate_document(title)` — Pindah fokus ke dokumen yang sudah terbuka.

### B. Primitif, Extrude, Revolve, Sweep & Loft (12)
- `add_box(width_mm, height_mm, depth_mm, name)` — Balok parametrik.
- `add_cylinder(diameter_mm, height_mm, name)` — Silinder (revolve sumbu Y).
- `add_disc(diameter_mm, thickness_mm, name, x_mm, y_mm)` — Cakram/flange sepanjang `+Z`.
- `add_cone(bottom_diameter_mm, top_diameter_mm, height_mm, name)` — Kerucut/frustum (revolve).
- `add_revolved_profile(profile_mm, angle_deg, name, corner_radii_mm, axis_mm)` — Revolve profil `[r, z]` atau sumbu bebas `axis_mm`.
- `add_swept_pipe(path_mm, diameter_mm, bend_radius_mm, name, smooth)` — Pipa/tabung bulat sepanjang jalur 2D dengan tekukan melengkung.
- `add_swept_profile(profile_mm, path_mm, bend_radius_mm, name, corner_radii_mm)` — Sweep profil tertutup apa saja sepanjang jalur 2D.
- `add_lofted_solid(profiles_mm, heights_mm, name)` — Loft 2+ profil poligon/bulat bertumpuk sepanjang `+Z` *(dipakai membuat helical flighting 3D kontinu 13-station)*.
- `loft_sketches(sketches, name)` — Loft antar 2+ sketch tertutup di plane mana saja.
- `add_extruded_profile(points_mm, depth_mm, name, corner_radii_mm, rotate_deg, about_mm, draft_deg, merge)` — Extrude poligon dengan fillet sudut, rotasi, draft, dan opsi `merge=False`.
- `add_extruded_profile_on_plane(points_mm, plane, depth_mm, reverse, name, corner_radii_mm, draft_deg, merge)` — Extrude poligon di plane referensi mana saja.
- `add_extruded_spline(points_mm, depth_mm, name)` — Extrude profil spline halus tertutup.

### C. Lubang, Boss, Pocket, Slot, Rib & Teks (12)
- `add_hole(diameter_mm, x_mm, y_mm, name)` — Lubang tembus bulat di sumbu depth.
- `add_counterbore_hole(clearance_diameter_mm, cbore_diameter_mm, cbore_depth_mm, x_mm, y_mm, name)` — Lubang counterbore.
- `add_hole_on_face(diameter_mm, face, x_mm, y_mm, z_mm, depth_mm, name)` — Lubang tembus/blind di planar face mana saja.
- `add_hole_wizard(kind, size, face, x_mm, y_mm, z_mm, depth_mm, fit, thread, name)` — Lubang standar ISO dari tabel Hole Wizard (clearance, cbore, csink, tapped, opsional ulir *modeled*).
- `add_thread(size, x_mm, y_mm, z_mm, length_mm, internal, name)` — Ulir metrik ISO asli (`M10x1.5`, dll.).
- `add_boss_on_face(diameter_mm, face, x_mm, y_mm, z_mm, height_mm, name)` — Boss bulat keluar dari planar face.
- `add_extruded_profile_on_face(points_mm, face, depth_mm, name, corner_radii_mm)` — Pad/boss poligon di planar face.
- `add_text_on_face(text, face, x_mm, y_mm, z_mm, height_mm, depth_mm, emboss, font, name)` — Ukir/timbulkan teks di planar face.
- `cut_profile(points_mm, depth_mm, name, corner_radii_mm, rotate_deg, about_mm)` — Pocket/cutout poligon dari muka `+Z`.
- `cut_profile_on_face(points_mm, face, depth_mm, name, corner_radii_mm)` — Pocket/cutout poligon di planar face mana saja.
- `cut_profile_through_plane(points_mm, plane, depth_mm, name, corner_radii_mm)` — Potong poligon dari Front/Top/Right atau plane bernama (dengan opsi `keep_inside`).
- `cut_offset_pocket(face, x_mm, y_mm, z_mm, rim_mm, depth_mm, name)` — Pocket otomatis meninggalkan bibir tebal `rim_mm`.
- `cut_slot(length_mm, width_mm, x_mm, y_mm, angle_deg, depth_mm, name)` — Lubang slot (obround) dengan sudut bebas.
- `add_extruded_slot(start_mm, end_mm, width_mm, depth_mm, name)` — Extrude bentuk stadium/tab membulat.
- `add_rib(start_mm, end_mm, toward_mm, thickness_mm, z_mm, name)` — Rib/gusset lurus hingga menyentuh body.

*(Catatan: daftar di subbagian C memuat 15 tool karena slot/rib/text/thread dikelompokkan bersama.)*

### D. Finishing, Pattern, Mirror, Plane & Multi-body (11)
- `add_fillet(radius_mm, edges, name, radii_at_mm, skip_shorter_mm)` — Fillet konstan maupun variabel.
- `add_full_round(face, x_mm, y_mm, z_mm, name)` — Full-round fillet untuk ujung rib.
- `add_chamfer(distance_mm, edges, name)` — Chamfer 45°.
- `add_shell(thickness_mm, open_face)` — Shell berongga (1 face, banyak face, atau tertutup).
- `add_linear_pattern(count, spacing_mm, direction, feature_name)` — Pola lurus fitur.
- `add_circular_pattern(count, center_x_mm, center_y_mm, feature_name)` — Pola melingkar fitur *(membutuhkan lubang tengah searah sumbu Z)*.
- `add_mirror(plane, offset_mm, features, name)` — Mirror fitur atau seluruh body.
- `add_plane(base, offset_mm, angle_deg, about, name)` — Plane referensi offset atau bersudut.
- `list_bodies()` — Daftar body dalam part (nama, volume, bounding box).
- `combine_bodies(operation, main, tools, name)` — `add` / `subtract` / `common`.
- `split_body(plane, name)` — Belah part jadi 2 body di suatu plane.

### E. Sketch & Feature History Parametrik (11)
- `add_sketch(plane, start_mm, segments, name)` — Sketch garis/busur/spline *fully defined*.
- `read_sketch(name)` — Baca kembali entitas, dimensi, dan status *fully defined* sketch.
- `extrude_sketch(sketch, depth_mm, reverse, name, up_to)` — Extrude dari sketch yang sudah ada.
- `cut_sketch(sketch, depth_mm, reverse, name)` — Cut dari sketch yang sudah ada.
- `list_dimensions(contains)` — Daftar seluruh dimensi part (atau yang difilter).
- `set_dimension(dimension_name, value_mm)` — Ubah dimensi penggerak, rebuild, dan laporkan `broken_features`.
- `list_features()` — Urutan feature tree + flag fitur gagal / sketch *under-defined*.
- `delete_feature(name, with_children, with_equations)` — Hapus fitur dengan aman (cek dependensi).
- `suppress_feature(name, suppress)` — Suppress/unsuppress fitur.
- `set_material(name, database, density_kg_m3)` — Atur material (atau custom density).
- `rebuild(top_only)` — Paksa rebuild & cek error mate/fitur.

### F. Equations (4)
- `set_equation(equation)` — Tambah/ganti persamaan atau variabel global.
- `set_equations(equations)` — Tambah/ganti banyak persamaan sekaligus (1 rebuild).
- `list_equations` — Daftar persamaan (nilai, global, broken).
- `delete_equation(equation)` — Hapus persamaan.

### G. Inspeksi, Mesh, QC, Export & Drawing Dasar (10)
- `get_mass_properties` — Volume, massa, density, luas permukaan, CoM, bounding box.
- `get_bounding_box` — Bounding box ketat part (mm).
- `list_faces(component)` — Daftar face (normal, area, center, radius silinder).
- `list_edges(face, feature, within_mm, min_length_mm)` — Daftar edge.
- `slice_mesh(path, axis, heights_mm, frame)` — Potong penampang STL/3MF menjadi poligon *(tanpa SolidWorks)*.
- `compare_with_mesh(path, axis, heights_mm, frame, offset_mm)` — Bandingkan model terhadap mesh referensi.
- `check_printability(up, overhang_deg, min_wall_mm)` — Cek overhang, pulau melayang, dan dinding tipis untuk 3D print.
- `export(path, file_format, quality, deviation_mm, angle_deg, per_component)` — Ekspor **STEP / STL / IGES / Parasolid / 3MF**.
- `screenshot(path, view, zoom_mm, show_planes, from_dir)` — Ambil PNG/JPG/TIF (bisa `zoom_mm` & `from_dir` bebas).
- `make_drawing(path)` — Gambar 2D otomatis (PDF / `.slddrw`, A4, 4 view + dimensi dasar).

### H. Assembly & Motion Analysis (16)
- `new_assembly` — Buat dokumen assembly kosong baru.
- `open_assembly(path)` / `save_assembly(path)` — Buka (termasuk impor STEP/IGES/Parasolid) & simpan `.sldasm`.
- `insert_component(path, x_mm, y_mm, z_mm, fixed)` — Masukkan part/sub-assembly tepat pada origin `(x, y, z)`.
- `list_components` — Nama, posisi, rotasi, bounding box, dan mate seluruh komponen.
- `delete_component(component)` — Hapus komponen beserta mate-nya.
- `replace_component(name, path, reattach_mates)` — Ganti file komponen tanpa merusak posisi/mate.
- `set_component_transform(name, x_mm, y_mm, z_mm, rx_deg, ry_deg, rz_deg)` — Geser/putar komponen & verifikasi balik.
- `add_mate(comp_a, face_a, comp_b, face_b, mate_type, distance_mm, angle_deg, flip)` — Mate `coincident`, `distance`, `parallel`, `perpendicular`, `angle`, `concentric`.
- `delete_mate(name)` / `suppress_mate(name, suppress)` — Hapus atau suppress mate.
- `check_interference` — Deteksi seluruh pasangan komponen yang bertabrakan + volume overlap (mm³).
- `measure_distance(component_a, component_b, point_mm, axis_mm)` — Jarak terkecil antar komponen / ke titik / ke sumbu.
- `get_assembly_bounding_box` — Bounding box total assembly.
- **`check_motion(dimension_name, values, distances)`** — Uji gerak mekanisme sepanjang rentang sudut/jarak (deteksi tabrakan & clearance minimum per langkah).
- **`swept_region(component, dimension, values, heights_mm, axis, margin_mm, tolerance_mm, frame)`** — Hitung area sapuan komponen bergerak pada bidang tertentu.

---

## 3. Kelebihan

- **Kompatibilitas versi paling luas & stabil:** Terbukti lulus selftest di **SolidWorks 2020 SP5, 2022 SP5, 2024 SP5, 2025, 2026, dan 2027 SP0** (multibahasa: EN, DE, FR, IT, ES, RU, ZH).
- **Verifikasi matematis ketat:** Hampir setiap tool langsung mengembalikan volume, massa, *bounding box*, `fully_defined`, dan `broken_features`.
- **Analisis gerak unik (`check_motion` & `swept_region`):** Sangat berguna untuk memeriksa clearance mekanisme bergerak (seperti *cam*, lengan, atau *filling head*).
- **Sangat aman & ringan token:** Hanya 88 tool tanpa *arbitrary code execution* — mudah dipahami model LLM dan tidak memerlukan mode pencarian khusus.
- **Dukungan mesh reverse-engineering (`slice_mesh`, `compare_with_mesh`) & `check_printability`:** Unggul untuk *3D printing* dan rekonstruksi dari STL/3MF.

---

## 4. Kekurangan (Termasuk Temuan Nyata di Sesi Proyek Kita)

- **Tidak ada *Sheet Metal*:** Tidak bisa membuat base/edge flange, sketched bend, atau ekspor *flat pattern* DXF.
- **Tidak ada *Weldments* & *FEA/Simulation*.**
- **Drawing 2D sangat terbatas:** Hanya `make_drawing(path)` A4 otomatis — tidak ada *BOM table*, *balloon*, *GD&T*, *datum tag*, *section/detail view*, maupun pengaturan skala/sheet.
- **Tidak ada *Configurations*, *Exploded View*, *Component Pattern/Mirror*, maupun *Pack and Go*.**
- **Tidak ada tool `create_helix` langsung:** Untuk membuat *helical screw flighting* pada proyek auger v2, kita harus memakai trik loft 360° 13-station (`add_lofted_solid`).
- **Keterbatasan pola melingkar pada solid revolve:** `add_circular_pattern` mencari sumbu silinder sejajar sumbu Z, sehingga gagal pada flange hasil `add_revolved_profile` (harus mengebor lubang baut satu per satu secara eksplisit — ditemui pada `14_Homogenizer_Flange_Lantern` dan `B04_Clamp_Flange_6Bolt`).
- **Batasan *face* non-planar:** `add_hole_on_face` / `add_boss_on_face` hanya bekerja pada *planar face*, tidak bisa langsung pada dinding tabung melengkung.
- **Tidak bisa *save on close*:** `close_part(save=True)` belum didukung; harus memanggil `save_part` / `save_assembly` terlebih dahulu.
- **Hanya bisa memakai template Y-up** (template Z-up ditolak otomatis).

---

## 5. Kapan Pakai `hjbaard` vs `SolidworksMCP-python`?

| Kebutuhan | Pilihan Terbaik |
| :--- | :--- |
| Stabilitas tinggi untuk pemodelan part/assembly harian & analisis gerak (`check_motion`, `swept_region`) | **`hjbaard/SolidWorks-MCP`** |
| Reverse-engineering STL/3MF & validasi *3D print* (`slice_mesh`, `check_printability`) | **`hjbaard/SolidWorks-MCP`** |
| Membuat **helix asli**, **sheet metal / flat pattern DXF**, **exploded view**, **configurations**, **Pack and Go** | **`SolidworksMCP-python`** |
| Membuat **drawing manufaktur lengkap** (A3, BOM, balloons, GD&T, datum, section/detail view) | **`SolidworksMCP-python`** |

Dokumentasi pembanding `SolidworksMCP-python`: [SOLIDWORKS_MCP_PYTHON_TOOLS.md](./SOLIDWORKS_MCP_PYTHON_TOOLS.md)
