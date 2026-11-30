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

### Referensi

- [Flutter Documentation](https://docs.flutter.dev/)
