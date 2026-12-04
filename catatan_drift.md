# Catatan Drift — Telaah `app_database.g.dart`

## 1. Apa perbedaan `AppProfile` (data class) dengan `AppProfilesCompanion`?

- **`AppProfile`** adalah data class hasil **membaca** satu baris tabel `app_profiles`
  (misalnya dari `select(...).get()`). Sifatnya read-only dan semua field wajib terisi,
  sesuai isi baris di database.
- **`AppProfilesCompanion`** dipakai untuk **menulis** (insert/update). Setiap field
  dibungkus `Value<T>`, sehingga bisa diisi sebagian (*partial*). Field yang tidak
  diisi berarti "jangan diubah" (saat update) atau "pakai default" (saat insert).

Singkatnya: `AppProfile` untuk hasil baca, `AppProfilesCompanion` untuk data yang akan ditulis.

## 2. Kapan kita pakai `Value()` dalam Companion?

- Pada konstruktor biasa `AppProfilesCompanion(...)`, semua field bertipe `Value`.
  `Value(x)` berarti "set kolom ini ke x", sedangkan `Value.absent()` berarti
  "jangan sentuh kolom ini".
- Pada `AppProfilesCompanion.insert(...)`, kolom yang wajib (`id`, `displayName`,
  `createdAt`) ditulis langsung tanpa `Value`, tetapi kolom opsional atau yang punya
  default (misalnya `pinHash`, `currencyCode`) harus dibungkus `Value(...)` kalau
  ingin diisi.
- `Value(null)` berbeda dari `Value.absent()`: yang pertama mengisi kolom nullable
  dengan NULL, yang kedua tidak mengubah apa pun.

Contoh dari praktikum: `icon: Value(cat.icon)` dan `isSystem: const Value(true)` pada seed kategori.

## 3. Mengapa `.g.dart` tidak boleh diedit manual?

File `.g.dart` adalah hasil generate otomatis oleh `build_runner` dari definisi tabel
dan `@DriftDatabase`. Setiap kali `dart run build_runner build` dijalankan, file itu
**ditulis ulang**, sehingga semua edit manual akan hilang. Kalau ingin mengubah isinya,
ubah sumbernya (class tabel atau `app_database.dart`), lalu generate ulang.
