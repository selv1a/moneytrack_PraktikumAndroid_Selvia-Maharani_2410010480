# Laporan Praktikum MoneyTrack — Pertemuan 1

**Foundation & Setup: Membangun Fondasi Aplikasi & Database**

**Nama** : Selvia Maharani  
**NIM** : 2410010480  
**Kelas** : 5E TI REG BJM  
**Tanggal** : 1 Desember 2026

---

## 1. Ringkasan yang dikerjakan

- Membuat proyek Flutter `moneytrack` dengan struktur folder Clean Architecture (`app`, `core`, `features`, `shared`).
- Membuat design token: `AppColors`, `AppSpacing`, `AppRadius`, dan `AppTheme` (Material 3).
- Mengatur navigasi dengan GoRouter + `StatefulShellRoute` (5 tab: Home, Transaksi, Anggaran, Laporan, Profil).
- Mengaktifkan Riverpod lewat `ProviderScope`.
- Membuat database Drift dengan 2 tabel (`app_profiles`, `workspaces`), `schemaVersion = 1`, dan `PRAGMA foreign_keys = ON`.
- Smoke test database berjalan di HP (Android) dan di Chrome (web).
- Tugas 2: menambahkan `darkTheme()` dan `themeMode: ThemeMode.system`.

## 2. Screenshot

### 2.1 Aplikasi shell dengan 5 tab (mode terang)

Tampilan Chrome:

![Home terang - Chrome](screenshots/01_home_light_chrome.png)

Tampilan HP:

<img src="screenshots/02_home_light_hp.jpeg" width="300" alt="Home terang - HP">

> Catatan: bottom navigation menampilkan 5 tab (Home, Transaksi, Anggaran, Laporan, Profil). Tab aktif berwarna biru `#2563EB`.

### 2.2 Smoke test database: SEMUA TEST PASSED

Tampilan HP:

<img src="screenshots/03_smoke_test_hp.jpeg" width="300" alt="Smoke test - HP">

Tampilan Chrome:

![Smoke test - Chrome](screenshots/05_smoke_test_chrome.png)

### 2.3 Dark theme (Tugas 2)

Tampilan HP:

<img src="screenshots/04_home_dark_hp.jpeg" width="300" alt="Home gelap - HP">

Tampilan Chrome:

![Home gelap - Chrome](screenshots/06_home_dark_chrome.png)

## 3. Mengapa Clean Architecture memisahkan domain dari presentation?

Clean Architecture memisahkan domain dari presentation agar aturan bisnis aplikasi tidak bergantung pada detail tampilan. Layer domain hanya berisi entity dan aturan dalam Dart murni tanpa import Flutter, sehingga bisa diuji dengan cepat tanpa emulator. Presentation berisi widget dan screen yang sering berubah, misalnya saat desain diganti atau tema ditambah, seperti dark theme pada praktikum ini. Karena dipisah, perubahan di UI tidak merusak logika bisnis. Presentation juga tidak boleh mengakses Drift secara langsung; ia hanya lewat repository, sehingga database bisa diganti tanpa mengubah layar. Aturan ketergantungan ini membuat kode lebih mudah dirawat, diuji, dan dikembangkan oleh banyak orang secara paralel.

## 4. Kendala dan solusi

| Kendala | Solusi |
|---|---|
| `build_runner` gagal menghasilkan `app_database.g.dart` | Menghapus `riverpod_generator`, `riverpod_lint`, `custom_lint` dari `pubspec.yaml` (belum dipakai di Pertemuan 1) dan menghapus `build.yaml`, lalu `flutter pub upgrade` |
| `widget_test.dart` error karena masih template counter | Diganti dengan tes yang memeriksa 5 tab pada `MoneyTrackApp` |
| Database tidak jalan di Chrome | Memakai `drift_flutter` serta menaruh `sqlite3.wasm` (versi 2.x) dan `drift_worker.js` di folder `web/` |
| `flutter analyze` menampilkan 6 info `deprecated_member_use` | Itu peringatan dari versi Flutter yang baru (`package:flutter/material.dart` ditandai deprecated). Bukan error, kode tetap berjalan |

## 5. Catatan

Langkah 7 (seed kategori) belum dijalankan karena tabel `categories` baru dibuat di Pertemuan 3, sesuai modul.
