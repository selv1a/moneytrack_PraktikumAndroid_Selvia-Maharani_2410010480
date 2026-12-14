# Laporan Praktikum MoneyTrack: Pertemuan 2
## Profil, Workspace & Keamanan

| | |
|---|---|
| Nama | Selvia Maharani |
| NPM | 2410010480 |
| Kelas | 5E TI REG BJM |

## 1. Screenshot Aplikasi

Aplikasi dijalankan di Android (HP) dan Chrome.

**Welcome**

<img src="screenshots/pertemuan_2/01_welcome.jpeg" width="260">

**Create Profile**

<img src="screenshots/pertemuan_2/02_buat_profil.jpeg" width="260">

**PIN Setup**

<img src="screenshots/pertemuan_2/03_buat_pin.jpeg" width="260">

**Create Workspace**

<img src="screenshots/pertemuan_2/04_buat_workspace.jpeg" width="260">

**Home dengan workspace switcher**

<img src="screenshots/pertemuan_2/05_home.jpeg" width="260">

**Menu switcher dan Tambah Workspace (Chrome)**

<img src="screenshots/pertemuan_2/06_menu_workspace.png" width="700">

**PIN Unlock (Chrome)**

<img src="screenshots/pertemuan_2/07_pin_unlock.png" width="700">

**PIN salah ditolak (Chrome)**

<img src="screenshots/pertemuan_2/08_pin_salah.png" width="700">

**Profil, biometrik nonaktif**

<img src="screenshots/pertemuan_2/09_profil_bio_off.jpeg" width="260">

**Profil, biometrik aktif**

<img src="screenshots/pertemuan_2/10_profil_bio_on.jpeg" width="260">

Saat aplikasi dibuka, muncul permintaan sidik jari dan berhasil membuka aplikasi. Dialog sidik jari tidak bisa di-screenshot di HP.

## 2. Bukti PIN Tidak Disimpan sebagai Plaintext

**Output pin_hash dan pin_salt di terminal (Chrome)**

<img src="screenshots/pertemuan_2/11_pin_hash.png" width="700">

`pin_hash` berupa 64 karakter heksadesimal (SHA-256), bukan angka PIN asli.

## 3. Mengapa salt unik per pengguna penting, padahal PIN-nya sama?

PIN hanya terdiri dari 6 digit, sehingga kemungkinannya terbatas, yaitu satu juta kombinasi. Banyak orang juga memilih PIN yang sama, misalnya 123456. Jika PIN hanya di-hash tanpa salt, PIN yang sama akan selalu menghasilkan hash yang sama. Penyerang yang melihat isi database dapat langsung tahu pengguna mana yang memakai PIN sama, dan cukup sekali menebak untuk membuka semuanya. Penyerang juga bisa menyiapkan tabel berisi hash dari seluruh kemungkinan PIN (rainbow table), lalu tinggal mencocokkannya.

Salt adalah data acak yang dibuat khusus untuk setiap pengguna dan digabungkan dengan PIN sebelum di-hash, pada MoneyTrack dengan format SHA-256(salt:pin). Akibatnya dua pengguna dengan PIN sama tetap memiliki hash yang berbeda. Tabel hash yang sudah disiapkan menjadi tidak berguna, dan penyerang harus menebak ulang untuk setiap pengguna.

Salt tidak perlu dirahasiakan, sehingga boleh disimpan di database bersama hash. Namun salt tidak membuat PIN 6 digit menjadi kuat: jika database bocor, satu juta kombinasi masih bisa dicoba dengan cepat. Untuk aplikasi produksi sebaiknya digunakan algoritma yang sengaja lambat, seperti Argon2 atau bcrypt.

## 4. Tugas Tambahan: Tambah Workspace

Menu **Tambah Workspace** ditambahkan pada workspace switcher. Workspace baru (tipe Pribadi atau Keluarga) langsung menjadi workspace aktif, dan pembuatnya tercatat sebagai owner.

## 5. Hasil Pengujian

- `flutter test`: 7 test lolos.
- `flutter analyze`: tidak ada error; muncul info `deprecated_member_use` pada import Material karena versi Flutter lebih baru daripada modul.
