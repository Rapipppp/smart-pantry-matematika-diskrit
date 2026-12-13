# Smart Pantry & Generator Paket Menu (*Set & Multiset Engine*)

Aplikasi Flutter lintas platform (Web, Desktop, Mobile) yang mengimplementasikan seluruh konsep **Himpunan (*Set*)** dan **Multiset** dari mata kuliah **Matematika Diskrit** untuk menyelesaikan masalah manajemen stok bahan dapur, pencocokan resep otomatis, daftar belanja rencana makan (*meal planner*), serta generator paket promo *bundling* kedai kuliner.

---

## Pemetaan 11 Konsep Matematika Diskrit

| No | Konsep Silabus | Notasi | Implementasi di Aplikasi |
|---:|:---|:---|:---|
| 1 | **Himpunan & Penyajian** | $S = \{x \mid x \in \text{Pantry}\}$ | Tabulasi bahan unik & filter kategori berbasis notasi pembentuk himpunan (`lib/screens/pantry_screen.dart`). |
| 2 | **Kardinalitas** | $\|S\|, \|R\|, \|\mathcal{P}(M)\|$ | Indikator variasi bahan unik, kompleksitas resep, dan ukuran himpunan kuasa. |
| 3 | **Himpunan Kosong** | $\emptyset$ | Kondisi stok habis total ($S = \emptyset$) dan irisan kosong ($S \cap R = \emptyset$). |
| 4 | **Himpunan Bagian** | $R \subseteq S$ & $R \subseteq_m S$ | Klasifikasi resep **100% Siap Masak** serta deteksi kasus $R \subseteq S$ namun takaran multiset kurang ($R \not\subseteq_m S$). |
| 5 | **Himpunan Sama & Ekuivalen** | $A = B$ & $\|A\| = \|B\|$ | Deteksi resep duplikat berbahan identik dan pengelompokan kelas ekuivalensi kompleksitas resep. |
| 6 | **Himpunan Saling Lepas** | $R \cap S = \emptyset$ & $R \cap A = \emptyset$ | Klasifikasi resep tidak tersedia dan filter otomatis bahan alergen/pantangan $A$. |
| 7 | **Operasi Himpunan** | $\cup, \cap, \setminus, \oplus$ | Pencocokan bahan serta **Komparator Diagram Venn Interaktif** dengan Beda Setangkup ($R_1 \oplus R_2$). |
| 8 | **Perampatan Operasi** | $\bigcup_{i=1}^n R_i$ & $\bigcap_{i=1}^n R_i$ | **Bahan Pokok Wajib** ($\bigcap R_i$) dan **Total Variasi Bahan** ($\bigcup R_i$) pada *Meal Planner*. |
| 9 | **Himpunan Kuasa (*Power Set*)** | $\mathcal{P}(M), \|\mathcal{P}(M)\| = 2^{\|M\|}$ | Generator paket *bundling* promo kedai dilengkapi *Power Set Guard* ($\|M\| \le 10 \Rightarrow 1.024$ kombinasi). |
| 10 | **Multiset & Operasinya** | $\cap_m, \cup_m, \setminus_m, +_m$ | Pengurangan stok otomatis saat memasak ($S \setminus_m R$) dan penambahan stok belanja ($S +_m \text{Belanja}$). |
| 11 | **Tipe `Set` Pemrograman** | `Set<String>` & `Map<String, int>` | Mesin murni `DiscreteMathEngine` (`lib/core/math_engine.dart`) dengan pencarian $O(1)$. |

---

## Struktur Modul Utama

* `lib/core/math_engine.dart` — Mesin fungsi murni Himpunan, Perampatan, Multiset, dan *Power Set*.
* `lib/state/pantry_controller.dart` — State terpusat, log operasi matematika *real-time*, dan ekspor JSON sesuai skema PRD.
* `lib/services/storage_service.dart` — Persistensi otomatis (`window.localStorage` di Web & file JSON lokal di Desktop/Mobile).
* `lib/screens/` — Antarmuka adaptif (Desktop Proyektor, Tablet, Mobile) untuk Pantry, Resep & Diagram Venn, Meal Planner, dan Generator Bundling.
* `lib/widgets/math_inspector_panel.dart` — Panel lipat **"Lihat Logika Matematika"** di setiap halaman serta sidebar **Math Inspector** mode presentasi akademik.

---

## Cara Menjalankan

```bash
# Menjalankan unit test & widget test
flutter test

# Menjalankan di Browser (Chrome / Edge) — direkomendasikan untuk presentasi
flutter run -d chrome

# Menjalankan di Desktop Windows
flutter run -d windows
```
