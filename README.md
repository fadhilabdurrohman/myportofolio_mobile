# MyPortofolio Mobile

[![CI](https://github.com/fadhilabdurrohman/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/fadhilabdurrohman/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi portofolio mobile yang dikembangkan dengan Flutter untuk memenuhi Tutorial dan Individual Assignment pada mata kuliah Pemrograman Berbasis Platform (CSGE602022) Ganjil 2026/2027.

## Identitas

- Nama: Fadhil Abdurrohman
- NPM: 2506656690
- Kelas: PBP B

## Struktur Kode

| Berkas atau kelas | Fungsi |
| --- | --- |
| `lib/main.dart` | Menjalankan aplikasi melalui `runApp()` dan mengatur `MaterialApp` beserta temanya. |
| `lib/menu.dart` | Menyimpan implementasi halaman utama dan komponen kartu. |
| `MyHomePage` | Menyusun halaman utama menggunakan `StatelessWidget`. |
| `InfoCard` | Menampilkan judul dan isi informasi identitas. |
| `ItemHomepage` | Menyimpan nama, ikon, dan warna sebuah tombol aksi. |
| `ItemCard` | Menampilkan tombol aksi dan menangani interaksi pengguna. |

## Daftar Tugas

- [Tugas 7](./tugas/tugas7.md)
- [Tugas 8](./tugas/tugas8.md)
- [Tugas 9](./tugas/tugas9.md)

## Tugas 9

### Pertanyaan Reflektif

> 1. Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

1. Pada model `Experience`, `FieldRename.snake` memetakan `startedAt` ke `started_at` secara otomatis. Ini mencegah Django menolak formulir karena widget salah mengirim nama field tanggal. `@JsonKey(includeToJson: false)` membuat Flutter tetap bisa membaca `id` dari respons, tetapi mengabaikannya saat POST karena Django yang membuat ID.

> 2. Mengapa `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan `null` pada respons HTTP non-2xx?

2. `initState()` membuat `Future` sekali saat halaman dibuka, sehingga pemanggilan ulang `build()` tidak mengirim GET berulang. `ApiException` menyimpan kode status dan pesan kesalahan. Dengan begitu, aplikasi dapat membedakan daftar kosong dari permintaan gagal dan meminta login ulang jika menerima `401`.

> 3. Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportfolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada backend Django?

3. `SessionAuthentication` memakai cookie sesi yang dikirim browser dan memerlukan token CSRF untuk operasi tulis. Pada Flutter, `AuthState` menyimpan token dan `ApiClient` mengirimkannya melalui header `Authorization: Token <key>` saat pengguna menekan **Save**. Backend mendukung keduanya agar Flutter dapat login melalui API dan web Django tetap menggunakan sesi.

> 4. Jelaskan peran job `build` (`very_good_workflows`) dan `build_apk` dalam pipeline `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

4. Job `build` menghasilkan serializer, memeriksa format kode, menjalankan `flutter analyze`, serta menjalankan tes dan menghitung coverage. Setelah `build` berhasil, `build_apk` membuat APK release dan mengunggahnya sebagai `app-release-apk`. Berkas `*.g.dart` diabaikan Git karena dapat dibuat ulang dari model sumber. Setiap job menjalankan `build_runner` sendiri karena keduanya memakai lingkungan yang terpisah.

### AI Disclosure

Pengerjaan tugas ini dibantu dengan Gen AI (ChatGPT) untuk memahami materi, meninjau kode, dan menyusun dokumentasi tugas ini.

- [ChatGPT](https://chatgpt.com/share/6b0d8c6b-86b4-83ec-be06-cb67bf129097)

### Penggunaan AI

- Menyesuaikan model dan tampilan detail Project serta Experience dengan data dari Django.
- Membantu menyusun jawaban tugas reflektif

### Referensi

- [Flutter Documentation](https://docs.flutter.dev/)

## Instalasi dan Setup

### 1. Unduh Flutter SDK

Buka [panduan instalasi Flutter](https://docs.flutter.dev/install/manual),
pilih sistem operasi dan arsitektur komputer, lalu unduh Flutter SDK.

### 2. Ekstrak Flutter SDK

Ekstrak arsip ke folder `dev` di direktori pengguna.

Contoh lokasi hasil ekstraksi:

- Windows: `C:\Users\<username>\dev\flutter`
- macOS/Linux: `~/dev/flutter`

### 3. Tambahkan Flutter ke PATH

**Windows:**

1. Buka **Environment Variables**.
2. Pada bagian **User variables**, pilih **Path**, lalu **Edit**.
3. Klik **New** dan tambahkan:

```text
C:\Users\<username>\dev\flutter\bin
```

Sesuaikan `<username>` dengan nama pengguna Windows.

**macOS/Linux:**

Tambahkan baris berikut ke konfigurasi shell:
`~/.zshrc` untuk Zsh atau `~/.bashrc` untuk Bash.

```bash
export PATH="$HOME/dev/flutter/bin:$PATH"
```

Setelah selesai, tutup dan buka kembali terminal.

### 4. Periksa Instalasi

```bash
flutter --version
dart --version
flutter doctor
```

Pastikan Flutter dan Dart dikenali oleh terminal.

### 5. Clone repository

```bash
git clone https://github.com/fadhilabdurrohman/myportofolio_mobile.git
cd myportofolio_mobile
```

### 6. Instal dependencies

```bash
flutter pub get
dart run build_runner build
```

`build_runner` menghasilkan `project.g.dart` dan `experience.g.dart` untuk konversi data JSON dari Django. Jalankan kembali perintah kedua setelah mengubah model.

### 7. Periksa perangkat

Pastikan Google Chrome sudah terpasang, kemudian jalankan:

```bash
flutter devices
```

Pastikan perangkat `Chrome (web)` dengan ID `chrome` tersedia.

### 8. Jalankan aplikasi

Jalankan Flutter di Chrome dengan backend Django yang sudah di-deploy di PWS:

```bash
flutter run -d chrome --web-port=7357 --dart-define=API_BASE_URL=https://fadhil-abdurrohman-myportofolio.pws.cs.ui.ac.id
```

- [Repositori backend Django](https://github.com/fadhilabdurrohman/myportofolio)
- [API Project](https://fadhil-abdurrohman-myportofolio.pws.cs.ui.ac.id/api/v1/projects/)
- [API Experience](https://fadhil-abdurrohman-myportofolio.pws.cs.ui.ac.id/api/v1/experiences/)

### 9. Periksa kode

```bash
flutter test
```

```bash
flutter analyze
```

Pastikan hasil analisis menunjukkan `No issues found`.
