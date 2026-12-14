# Smart Pantry & Generator Paket Menu (PRD v1.1)

Aplikasi Flutter lintas platform (Web, Desktop, Mobile) untuk mengelola stok dapur, mencocokkan resep otomatis dengan filter alergi/pantangan, membuat daftar belanja dari rencana makan, serta membangkitkan variasi paket promo (*bundling*) kedai kuliner.

Di balik antarmuka yang bersih dan ramah pengguna awam (*Zero-Math UI Policy* sesuai PRD v1.1), seluruh mesin logika (`lib/core/math_engine.dart`) mengimplementasikan 11 konsep **Himpunan (*Set*)** dan **Multiset** dari mata kuliah **Matematika Diskrit**, lengkap dengan **Mode Akademik** (*opt-in toggle*) yang memunculkan **Math Inspector** saat presentasi ke dosen.

---

## Pemetaan 11 Konsep Matematika Diskrit (*Under-the-Hood*)

| No | Konsep Silabus | Notasi Internal (`math_engine.dart`) | Manifestasi Fitur di UI (Bahasa Awam) |
|---:|:---|:---|:---|
| 1 | **Himpunan & Penyajian** | $S = \{x \mid x \in \text{Pantry}\}$ | Daftar **Stok Dapur** unik & filter kategori. |
| 2 | **Kardinalitas** | $\|S\|, \|R\|, \|\mathcal{P}(M)\|$ | Kartu ringkasan angka bersih (**Jenis Bahan**, **Total Unit Stok**, **Resep Siap Masak**, **Bahan Ditampilkan**). |
| 3 | **Himpunan Kosong** | $\emptyset$ | Tampilan *empty state* ramah pengguna (*"Stok dapur masih kosong"*, *"Belum ada resep cocok"*). |
| 4 | **Himpunan Bagian** | $R \subseteq S$ & $R \subseteq_m S$ | Badge **Siap Masak** dan deteksi **Takaran Kurang** ketika jenis bahan lengkap namun jumlah stok kurang. |
| 5 | **Himpunan Sama & Ekuivalen** | $A = B$ & $\|A\| = \|B\|$ | Tab **Resep Mirip & Duplikat** (peringatan resep duplikat & pengelompokan berdasarkan jumlah bahan). |
| 6 | **Himpunan Saling Lepas** | $R \cap S = \emptyset$ & $R \cap A = \emptyset$ | Filter **Alergi & Pantangan** dan status **Bahan Tidak Tersedia**. |
| 7 | **Operasi Himpunan** | $\cup, \cap, \setminus, \oplus$ | Persentase bahan tersedia, daftar bahan kurang, dan fitur **Bandingkan 2 Resep**. |
| 8 | **Perampatan Operasi** | $\bigcup_{i=1}^n R_i$ & $\bigcap_{i=1}^n R_i$ | **Bahan Wajib Ada** & **Semua Bahan yang Dibutuhkan** pada **Rencana Makan**. |
| 9 | **Himpunan Kuasa (*Power Set*)** | $\mathcal{P}(M), \|\mathcal{P}(M)\| = 2^{\|M\|}$ | **Generator Paket Promo** dengan batas maksimal 10 menu ($2^{10} = 1.024$ kombinasi). |
| 10 | **Multiset & Operasinya** | $\cap_m, \cup_m, \setminus_m, +_m$ | Pemotongan stok otomatis saat **Masak Sekarang** dan penambahan stok saat **Sudah Dibeli**. |
| 11 | **Tipe `Set` Pemrograman** | `Set<String>` & `Map<String, int>` | Mesin murni `DiscreteMathEngine` (`lib/core/math_engine.dart`) dengan pencarian $O(1)$. |

---

## Mode Akademik & Math Inspector

* **Default (MATI / OFF):** Antarmuka 100% bersih dari simbol maupun istilah matematika (*Zero-Math UI Policy*).
* **Aktifkan saat Demo/Presentasi:** Nyalakan sakelar **Mode Akademik** di bagian bawah sidebar (Desktop) atau di menu titik tiga kanan atas (Mobile/Tablet) untuk menampilkan:
  * Panel **Math Inspector** (*Live*, *11 Silabus*, *Log & JSON*).
  * Panel lipat **"Lihat Logika Matematika"** di setiap modul.
  * Label notasi himpunan dan multiset pendamping pada navigasi, kartu statistik, dan pembanding resep.

---

## Struktur Modul Utama

* `lib/core/math_engine.dart` — Mesin fungsi murni Himpunan, Perampatan, Multiset, dan *Power Set*.
* `lib/state/pantry_controller.dart` — State terpusat, sakelar `isAcademicMode`, log operasi matematika *real-time*, dan ekspor JSON.
* `lib/services/storage_service.dart` — Persistensi otomatis (`window.localStorage` di Web & file JSON lokal di Desktop/Mobile).
* `lib/screens/` — Antarmuka adaptif (Desktop, Tablet, Mobile) untuk **Stok Dapur**, **Resep & Alergen**, **Rencana Makan**, dan **Paket Promo**.
* `lib/widgets/academic_mode_scope.dart` — Inherited scope untuk mengatur visibilitas elemen akademik secara reaktif.
* `lib/widgets/math_inspector_panel.dart` — Panel lipat **"Lihat Logika Matematika"** serta sidebar **Math Inspector**.

---

## Cara Menjalankan

```bash
# Menjalankan unit test & widget test
flutter test

# Menjalankan di Browser (Chrome / Edge)
flutter run -d chrome

# Menjalankan di Desktop Windows
flutter run -d windows
```
