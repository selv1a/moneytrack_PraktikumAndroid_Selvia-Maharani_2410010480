# MoneyTrack

Aplikasi manajemen keuangan pribadi dan keluarga berbasis Flutter. Dikembangkan sebagai proyek praktikum Pemrograman Android.

MoneyTrack dirancang bukan sekadar pencatat pengeluaran, tetapi sebagai **Personal Finance Management System** yang membantu pengguna memahami kondisi keuangan, mengendalikan pengeluaran, dan mencapai target finansial.

**Nama** : Selvia Maharani  
**NIM** : 2410010480  
**Kelas** : 5E TI REG BJM

---

## Status Pengerjaan

| Pertemuan | Materi | Status |
|---|---|---|
| 1 | Foundation & Setup: struktur proyek, design system, GoRouter, Riverpod, database Drift | Selesai |
| 2 | _(menyusul)_ | - |
| 3 | _(menyusul)_ | - |

Laporan Pertemuan 1 ada di [`laporan_pertemuan_1.md`](laporan_pertemuan_1.md), dan catatan Drift ada di [`catatan_drift.md`](catatan_drift.md).

## Fitur yang sudah ada (Pertemuan 1)

- Struktur folder Clean Architecture (`app`, `core`, `features`, `shared`)
- Design system: warna, spacing, radius, dan tema Material 3
- Tema terang dan gelap (mengikuti pengaturan sistem)
- Navigasi 5 tab dengan GoRouter `StatefulShellRoute` (Home, Transaksi, Anggaran, Laporan, Profil)
- State management dengan Riverpod
- Database lokal Drift (SQLite) dengan tabel `app_profiles` dan `workspaces`
- Berjalan di Android dan web (Chrome)

## Tampilan

| Mode terang | Mode gelap |
|---|---|
| <img src="screenshots/02_home_light_hp.jpeg" width="220"> | <img src="screenshots/04_home_dark_hp.jpeg" width="220"> |

Smoke test database:

<img src="screenshots/03_smoke_test_hp.jpeg" width="220">

## Teknologi

| Kebutuhan | Package |
|---|---|
| State management | `flutter_riverpod` |
| Routing | `go_router` |
| Database lokal | `drift`, `drift_flutter`, `sqlite3_flutter_libs` |
| Utilitas | `uuid`, `intl`, `crypto`, `path_provider` |
| Code generation | `build_runner`, `drift_dev` |

## Struktur Folder

```
lib/
├── app/          # Konfigurasi aplikasi: root widget, router, theme
├── core/         # Infrastruktur lintas fitur: database, utils, widgets
├── features/     # Satu folder = satu fitur (domain, data, presentation)
└── shared/       # Dipakai banyak fitur, bukan domain spesifik
```

Aturan arsitektur:
1. Layer `domain` tidak boleh mengimpor `package:flutter/...`
2. Layer `presentation` tidak boleh mengimpor `package:drift/...`; akses database lewat repository
3. Layer `data` boleh mengetahui Drift dan DTO, tetapi tidak mengetahui UI

## Cara Menjalankan

Prasyarat: Flutter SDK, Dart SDK, dan Android Studio atau HP Android dengan USB Debugging.

```bash
# 1. Clone repo
git clone https://github.com/selv1a/moneytrack_PraktikumAndroid_Selvia-Maharani_2410010480.git
cd moneytrack_PraktikumAndroid_Selvia-Maharani_2410010480

# 2. Install dependency
flutter pub get

# 3. Generate kode Drift
dart run build_runner build --delete-conflicting-outputs

# 4. Jalankan
flutter devices
flutter run -d <id-perangkat>      # HP atau emulator
flutter run -d chrome              # web
```

Untuk versi web, berkas `web/sqlite3.wasm` dan `web/drift_worker.js` sudah disertakan di repo.

## Catatan

- `flutter analyze` menampilkan beberapa info `deprecated_member_use` karena versi Flutter yang dipakai menandai `package:flutter/material.dart` sebagai deprecated. Itu bukan error dan tidak memengaruhi aplikasi.
- Data di web tersimpan di browser dan terpisah dari data di HP.

## Referensi

- [Flutter](https://docs.flutter.dev)
- [GoRouter](https://pub.dev/packages/go_router)
- [Drift](https://drift.simonbinder.eu)
- [Riverpod](https://riverpod.dev)
