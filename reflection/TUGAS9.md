# Assignment 9: Flutter Backend Integration, Authentication, and CI/CD

## Features

### Fitur yang Diimplementasikan

#### 1. Model JSON dan Code Generation

Membuat model `Project` pada `lib/models/project.dart` dan `Experience` pada `lib/models/experience.dart` dengan menggunakan anotasi `@JsonSerializable`. Field `id` yang dibuat oleh server menggunakan `@JsonKey(includeToJson: false)` agar tidak disertakan ketika mengirim data melalui POST. Sementara itu, field yang bersifat opsional diberikan nilai default, seperti `image` yang akan berisi string kosong jika tidak memiliki nilai. File `*.g.dart` dibuat secara otomatis menggunakan perintah `dart run build_runner build`. File tersebut dimasukkan ke dalam `.gitignore` dan dikecualikan dari proses analisis melalui `analysis_options.yaml`.

#### 2. Integrasi Backend (GET dan POST)

File `lib/services/api_client.dart` berisi kelas `ApiClient` yang digunakan untuk berkomunikasi dengan backend. Kelas ini menyediakan metode `getProjects()` dan `getExperiences()` untuk mengambil data menggunakan GET, serta `createProject()` dan `createExperience()` untuk mengirim data menggunakan POST.

Setiap permintaan yang membutuhkan autentikasi menyertakan token melalui header `Authorization: Token <key>`. Selain itu, terdapat metode `obtainToken()` untuk mendapatkan token saat login dan `logout()` untuk mengakhiri sesi. Apabila server memberikan respons dengan status selain 2xx, `ApiClient` akan melempar `ApiException`.

#### 3. List Screen dan Detail Screen

`ProjectListScreen` dan `ExperienceListScreen` menggunakan `FutureBuilder` untuk menampilkan data yang diambil dari API. Objek `Future` dibuat di dalam `initState()` agar permintaan tidak dijalankan berulang kali setiap kali widget dibangun ulang. Fitur `RefreshIndicator` juga ditambahkan agar pengguna dapat memperbarui daftar dengan menarik layar ke bawah.

Aplikasi menangani beberapa kondisi, seperti proses loading, error yang dilengkapi tombol Retry, dan kondisi ketika daftar belum memiliki data. Jika salah satu item dipilih, aplikasi akan membuka `ProjectDetailScreen` atau `ExperienceDetailScreen` untuk menampilkan informasi lengkap. Gambar hanya ditampilkan apabila URL yang tersedia tidak kosong. Kartu aksi "Lihat Proyek" dan "Lihat Experience" pada halaman utama serta menu yang tersedia di `LeftDrawer` juga sudah dihubungkan ke halaman daftar masing-masing.

#### 4. Autentikasi Token dan Route Guard

`AuthState` menggunakan `ChangeNotifier` untuk menyimpan token selama aplikasi berjalan dan mengatur status login pengguna. Kelas `ApiClient` dan `AuthState` kemudian disediakan ke seluruh bagian aplikasi melalui `MultiProvider` yang diatur di `main.dart`.

Pada `LoginScreen`, pengguna dapat memasukkan username dan password untuk mendapatkan token autentikasi. Fungsi `ensureLoggedIn()` yang terdapat di `lib/widgets/auth_guard.dart` digunakan untuk memastikan pengguna sudah login sebelum melakukan tindakan tertentu, seperti membuka formulir atau menghapus data. Menu pada drawer akan menyesuaikan dengan kondisi login pengguna, yaitu menampilkan Login ketika belum login dan Logout ketika sudah login. Selain itu, tombol Logout pada halaman utama juga terhubung dengan `AuthState.logout()`.

#### 5. Pengiriman Formulir Terautentikasi

Formulir Project (`project_form.dart`) dan Experience (`experience_form.dart`) menggunakan `ensureLoggedIn()` ketika tombol Simpan ditekan. Setelah pengguna berhasil login, data formulir dikirim ke API melalui metode POST dengan menggunakan token yang tersimpan di `AuthState`. Penanganan error dilakukan melalui `ApiException`. Jika server memberikan status 401, sesi pengguna akan dihapus dan pengguna diminta untuk login kembali. Sementara itu, status 403 dan kesalahan lainnya akan ditampilkan melalui `SnackBar`. Jika data berhasil disimpan, aplikasi akan menampilkan dialog konfirmasi yang berisi informasi data tersebut. Tombol "Lihat Daftar" pada dialog akan membuka halaman daftar terbaru sehingga data yang baru ditambahkan dapat langsung terlihat.

#### 6. Konfigurasi Backend Django

Pada backend Django, `rest_framework.authtoken` dan `django-cors-headers` diaktifkan untuk mendukung autentikasi token dan komunikasi antara Flutter dengan backend. `TokenAuthentication` ditambahkan sebelum `SessionAuthentication` pada `DEFAULT_AUTHENTICATION_CLASSES`. Selain itu, endpoint `/api/v1/auth/token/` dan `/api/v1/auth/logout/` dibuat untuk menangani proses login dan logout. Dekorator `@authentication_classes([SessionAuthentication])` pada view Experience dihapus agar permintaan menggunakan token juga dapat diproses. Alamat `10.0.2.2` turut ditambahkan ke `ALLOWED_HOSTS` agar emulator Android dapat mengakses backend yang berjalan di komputer.

#### 7. CI/CD

Workflow CI/CD dibuat pada `.github/workflows/main.yaml` dengan menggunakan dua job, yaitu `build` yang memanfaatkan `very_good_workflows` dan `build_apk` untuk menghasilkan file APK. Job `build_apk` akan mengunggah hasil build sebagai artefak dengan nama `app-release-apk`. Status keberhasilan workflow juga dapat dilihat melalui badge CI yang dipasang pada bagian atas README.

### Fitur Tambahan

Selain fitur utama yang diminta, terdapat beberapa fitur tambahan yang dikembangkan untuk melengkapi aplikasi:

- **DELETE terautentikasi:** Halaman detail Project dan Experience dilengkapi tombol Hapus di bagian bawah. Sebelum data dihapus, pengguna harus login dan memberikan konfirmasi melalui dialog. Setelah itu, aplikasi mengirim permintaan DELETE menggunakan token. Jika berhasil, daftar akan dimuat ulang. Error dengan status 401, 403, dan 404 juga ditangani sesuai dengan jenis kesalahannya.
- **Penanganan error yang lebih aman:** Aplikasi tidak menampilkan isi respons server secara langsung ketika terjadi error. Sebagai gantinya, aplikasi menampilkan kode status atau pesan umum yang lebih mudah dipahami.
- **Validasi URL:** Fungsi `validateUrl` pada `lib/utils/validators.dart` digunakan untuk memeriksa URL gambar. Kolom boleh dikosongkan, tetapi jika diisi, URL harus menggunakan awalan `http://` atau `https://`.
- **Utilitas tanggal:** File `lib/utils/date_utils.dart` menyediakan fungsi untuk mengubah format tanggal menjadi `yyyy-MM-dd` ketika dikirim ke API dan `dd/mm/yyyy` ketika ditampilkan pada aplikasi.
- **Penanda Experience unggulan:** Experience yang memiliki nilai `is_featured` berupa `true` akan ditandai dengan ikon bintang pada halaman daftar.
- **Tautan Education pada drawer:** Menambahkan menu "Lihat Education" pada drawer serta menyamakan ikon "Add" yang digunakan pada drawer dan kartu di halaman utama.

## Project Structure

| File | Fungsi |
|------|--------|
| `lib/main.dart` | Menjadi titik awal aplikasi, mengatur tema, dan menyediakan `ApiClient` serta `AuthState` melalui `MultiProvider`. |
| `lib/config.dart` | Menyimpan konfigurasi `apiBaseUrl` yang dapat diubah menggunakan `--dart-define=API_BASE_URL`. |
| `lib/models/project.dart` | Berisi model `Project` yang menggunakan `@JsonSerializable`. |
| `lib/models/experience.dart` | Berisi model `Experience` yang menggunakan `@JsonSerializable`. |
| `lib/services/api_client.dart` | Mengatur komunikasi HTTP dengan backend untuk GET, POST, DELETE, autentikasi token, dan logout, serta menangani `ApiException`. |
| `lib/services/auth_state.dart` | Mengelola token dan status login pengguna serta memberi tahu widget ketika terjadi perubahan status login atau logout. |
| `lib/screens/menu.dart` | Menampilkan halaman utama aplikasi yang berisi kartu-kartu aksi. |
| `lib/screens/project_list_screen.dart` | Menampilkan daftar proyek yang diperoleh dari API. |
| `lib/screens/project_detail_screen.dart` | Menampilkan informasi lengkap proyek dan menyediakan tombol hapus. |
| `lib/screens/project_form.dart` | Menyediakan formulir untuk menambahkan proyek melalui API. |
| `lib/screens/experience_list_screen.dart` | Menampilkan daftar Experience yang diperoleh dari API. |
| `lib/screens/experience_detail_screen.dart` | Menampilkan informasi lengkap Experience dan menyediakan tombol hapus. |
| `lib/screens/experience_form.dart` | Menyediakan formulir untuk menambahkan Experience melalui API. |
| `lib/screens/login_screen.dart` | Menyediakan halaman login untuk mendapatkan token autentikasi. |
| `lib/screens/education_form.dart` | Berisi formulir Education yang dibuat pada Assignment 8. |
| `lib/screens/section_page.dart` | Menampilkan halaman daftar dengan data statis, yaitu Education. |
| `lib/widgets/auth_guard.dart` | Berisi fungsi `ensureLoggedIn()` untuk memastikan pengguna sudah login sebelum melakukan tindakan tertentu. |
| `lib/widgets/delete_confirmation.dart` | Menyediakan dialog untuk meminta konfirmasi sebelum data dihapus. |
| `lib/widgets/left_drawer.dart` | Mengatur menu navigasi, termasuk pilihan Login dan Logout. |
| `lib/widgets/project_card.dart` | Berisi widget `ItemCard` serta mengatur navigasi ketika kartu dipilih. |
| `lib/utils/validators.dart` | Menyediakan fungsi untuk melakukan validasi pada formulir. |
| `lib/utils/date_utils.dart` | Menyediakan fungsi untuk mengubah format tanggal. |
| `.github/workflows/main.yaml` | Berisi konfigurasi pipeline CI/CD menggunakan GitHub Actions. |

Untuk backend Django yang berada di repositori terpisah, bagian yang digunakan meliputi `portofolio/settings.py` untuk konfigurasi autentikasi dan CORS, `main/api_views.py` untuk mengatur view API dan `api_logout`, serta `main/api_urls.py` untuk menentukan rute API dan endpoint token.

## Backend dan API

- Repositori backend Django: [syakhrnss/myportofolio](https://github.com/syakhrnss/myportofolio)
- URL API yang sudah di-deploy: https://arsya-khairunissa-myportofolio.pws.cs.ui.ac.id
- Endpoint yang digunakan:
  - `GET /api/v1/projects/` dan `GET /api/v1/experience/` untuk mengambil data tanpa perlu login.
  - `POST /api/v1/projects/` dan `POST /api/v1/experience/` untuk menambahkan data dengan autentikasi token.
  - `DELETE /api/v1/projects/<id>/` dan `DELETE /api/v1/experience/<id>/` untuk menghapus data dengan autentikasi token.
  - `POST /api/v1/auth/token/` untuk mendapatkan token berdasarkan username dan password.
  - `POST /api/v1/auth/logout/` untuk mencabut token yang sedang digunakan.

Operasi yang mengubah data hanya dapat dilakukan oleh akun pemilik portofolio. Jika operasi tersebut dilakukan menggunakan akun lain, server akan memberikan respons 403.

## Cara Menjalankan

Pastikan Flutter sudah terpasang pada perangkat. Sebelum menjalankan aplikasi Flutter, jalankan backend Django terlebih dahulu menggunakan `python manage.py runserver`. Selanjutnya, buka terminal pada folder proyek Flutter dan jalankan perintah berikut:

```bash
flutter pub get
dart run build_runner build
flutter analyze
```

Perintah `build_runner` harus dijalankan karena file `*.g.dart` tidak disimpan di Git. Dengan demikian, file tersebut perlu dibuat kembali sebelum aplikasi dijalankan.

Untuk menjalankan aplikasi melalui Chrome dengan backend Django yang berjalan secara lokal, gunakan perintah:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Jika ingin menjalankan aplikasi melalui emulator Android, gunakan perintah berikut:

```bash
flutter run
```

Alamat bawaan `http://10.0.2.2:8000` sudah diarahkan ke komputer yang menjalankan emulator sehingga emulator dapat mengakses backend lokal.

Sementara itu, jika ingin menggunakan backend yang sudah di-deploy, jalankan perintah berikut dengan mengganti `<domain-backend-kamu>` menggunakan alamat backend yang sebenarnya:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://<domain-backend-kamu>
```

## Cara Menguji

1. Jalankan backend Django dan aplikasi Flutter sesuai dengan langkah-langkah pada bagian sebelumnya.
2. Sebelum login, buka menu "Lihat Proyek" dan "Lihat Experience". Pastikan kedua daftar berhasil ditampilkan. Pilih salah satu item untuk memastikan halaman detail dapat dibuka dan seluruh informasi ditampilkan.
3. Lakukan refresh dengan menarik halaman daftar ke bawah. Pastikan data berhasil dimuat kembali.
4. Pilih "Tambah Experience" atau "Tambah Proyek" tanpa login. Pastikan aplikasi mengarahkan pengguna ke halaman login.
5. Login menggunakan akun pemilik portofolio, kemudian isi formulir dengan data yang valid dan tekan Simpan. Pastikan dialog konfirmasi muncul. Setelah itu, tekan "Lihat Daftar" dan periksa apakah data yang baru ditambahkan sudah muncul. Periksa juga melalui web Django untuk memastikan data berhasil tersimpan.
6. Coba hapus data pengujian melalui tombol Hapus pada halaman detail. Pastikan dialog konfirmasi ditampilkan dan data yang dipilih benar-benar hilang dari daftar maupun web Django.
7. Lakukan logout melalui drawer atau kartu Logout pada halaman utama. Pastikan tindakan Tambah dan Hapus kembali meminta pengguna untuk login.
8. Untuk menguji penanganan error 401, login melalui Flutter terlebih dahulu, kemudian hapus token akun tersebut melalui Django Admin pada bagian Auth Token. Setelah itu, coba kirim formulir atau hapus data. Aplikasi seharusnya menghapus sesi yang sudah tidak valid dan meminta pengguna login kembali.
9. Buka tab Actions pada GitHub dan pastikan workflow CI berhasil dijalankan, ditandai dengan status hijau pada job `build` dan `build_apk`. Periksa juga apakah artefak `app-release-apk` sudah tersedia untuk diunduh.

## Pertanyaan Reflektif

### Assignment 9

1. Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

   Dengan menggunakan model, setiap field cukup didefinisikan satu kali di dalam kelas dan keberadaannya dapat diperiksa oleh compiler. Berbeda dengan `Map`, yang menggunakan teks sebagai kunci dan tidak melakukan pemeriksaan terhadap penulisan kunci tersebut. Anotasi `@JsonSerializable(fieldRename: FieldRename.snake)` berfungsi mengubah nama field Dart yang menggunakan format camelCase menjadi snake_case secara otomatis. Contohnya, `startedAt` akan diubah menjadi `started_at` agar sesuai dengan format JSON yang digunakan Django. Sementara itu, `@JsonKey(includeToJson: false)` digunakan pada field yang nilainya dibuat atau dihitung oleh server, seperti `id`, `category_display`, dan `is_ongoing`, sehingga field tersebut tidak ikut dikirim ketika melakukan POST.

   Salah satu kesalahan yang dapat dihindari pada model Experience adalah kesalahan dalam penulisan nama kunci JSON. Jika menggunakan `Map` secara langsung dan tidak sengaja menulis `'startedAt'` вместо `'started_at'`, kesalahan tersebut tidak akan terdeteksi ketika kode ditulis. Masalahnya baru terlihat saat aplikasi dijalankan, ketika Django memberikan respons 400 karena menganggap field `started_at` belum diisi. Dengan menggunakan model, nama kunci JSON dibuat secara otomatis berdasarkan field yang sudah didefinisikan. Hal ini mengurangi kemungkinan terjadinya kesalahan penulisan. Selain itu, model juga dapat menangani nilai kosong, misalnya `thumbnail` yang diperbolehkan bernilai `null`, sehingga risiko kesalahan tipe data yang menyebabkan aplikasi mengalami crash dapat dikurangi.

2. Mengapa `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan `null` pada respons HTTP non-2xx?

   Fungsi `build()` dapat dijalankan berkali-kali dalam berbagai kondisi, misalnya ketika `setState` dipanggil, keyboard muncul, atau orientasi layar berubah. Jika objek `Future` dibuat langsung di dalam `build()`, setiap kali widget dibangun ulang, permintaan HTTP baru juga akan dibuat.

   Akibatnya, server dapat menerima permintaan yang berulang, tampilan kembali ke kondisi loading, dan data terus dimuat meskipun sebenarnya tidak diperlukan. Oleh karena itu, objek `Future` dibuat di dalam `initState()` agar permintaan hanya dilakukan satu kali ketika halaman pertama kali dibuka. Jika pengguna ingin memuat ulang data melalui tarik-untuk-refresh atau tombol Retry, objek `Future` baru dapat dibuat secara sengaja melalui `setState`.

   Penggunaan `ApiException` juga lebih baik karena dapat menyimpan informasi mengenai kode status dan isi respons dari server. Dengan informasi tersebut, aplikasi dapat membedakan penyebab terjadinya error. Contohnya, status 401 menunjukkan bahwa sesi tidak valid dan pengguna perlu login kembali, status 403 menunjukkan bahwa pengguna tidak memiliki izin, sedangkan status 404 berarti data tidak ditemukan. Kesalahan jaringan juga dapat ditangani ketika server tidak dapat dihubungi.

   Informasi tersebut dapat digunakan oleh `FutureBuilder` untuk menampilkan pesan error dan tombol Retry melalui `snapshot.hasError`. Sebaliknya, jika `ApiClient` hanya mengembalikan `null`, informasi mengenai penyebab kegagalan akan hilang. Akibatnya, aplikasi bisa menganggap data kosong padahal sebenarnya terjadi error, atau mengalami crash jika nilai `null` tidak diperiksa oleh bagian kode yang memanggilnya.

3. Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportfolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada backend Django?

   `SessionAuthentication` menggunakan cookie untuk mengelola sesi pengguna. Setelah pengguna login, server menyimpan informasi sesi dan browser menyimpan cookie `sessionid`. Cookie tersebut kemudian dikirim secara otomatis setiap kali browser melakukan permintaan ke server. Untuk permintaan yang mengubah data, mekanisme ini juga membutuhkan token CSRF. Oleh karena itu, metode ini lebih cocok digunakan pada aplikasi web karena browser sudah menangani pengiriman cookie secara otomatis.

   Sementara itu, `TokenAuthentication` menggunakan token yang dikirim melalui header `Authorization: Token <key>`. Klien perlu menyimpan token tersebut dan menyertakannya pada setiap permintaan yang membutuhkan autentikasi. Metode ini tidak bergantung pada cookie maupun mekanisme CSRF. Token juga dapat dicabut oleh server, seperti yang dilakukan melalui endpoint logout.

   Aplikasi Flutter menggunakan `TokenAuthentication` karena tidak memiliki mekanisme pengelolaan cookie dan CSRF secara otomatis seperti browser. Dengan token, proses autentikasi menjadi lebih sederhana dan dapat digunakan baik pada emulator Android maupun Chrome.

   Meskipun demikian, `SessionAuthentication` tetap diaktifkan karena website portofolio dan Django Admin masih menggunakan autentikasi berbasis cookie. Jika metode tersebut dihapus, proses login pada website dapat terganggu. Oleh karena itu, kedua metode dimasukkan ke dalam `DEFAULT_AUTHENTICATION_CLASSES`, dengan `TokenAuthentication` ditempatkan pada urutan pertama. Dengan konfigurasi ini, backend dapat melayani aplikasi dengan mekanisme autentikasi yang berbeda. Permintaan yang tidak memiliki token valid juga akan mendapatkan respons 401.

4. Jelaskan peran job `build` (`very_good_workflows`) dan `build_apk` dalam pipeline `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

   Job `build` merupakan bagian dari proses CI yang menggunakan workflow `VeryGoodOpenSource/very_good_workflows` (`flutter_package.yml@v2`). Workflow ini menjalankan beberapa tahapan pemeriksaan secara otomatis. Tahapan tersebut meliputi perintah `setup` yang sudah ditentukan, seperti `build_runner` untuk menghasilkan file `*.g.dart`, pemeriksaan format kode menggunakan `dart format`, analisis statis melalui `flutter analyze`, serta pelaksanaan pengujian dan perhitungan test coverage. Workflow juga memeriksa apakah nilai coverage sudah memenuhi batas minimum yang ditentukan.

   Pada pipeline ini, nilai `min_coverage` diatur menjadi 0 karena pengujian belum dibahas. Selain itu, file `*.g.dart` tidak disertakan dalam perhitungan coverage.

   Berbeda dengan job `build`, job `build_apk` merupakan bagian dari proses CD yang hanya dijalankan apabila job `build` berhasil. Hal ini diatur melalui `needs: build`. Pada tahap ini, Flutter disiapkan terlebih dahulu, kemudian `flutter pub get` dan `build_runner` dijalankan. Setelah itu, aplikasi dibangun menjadi APK release dengan menggunakan nilai `API_BASE_URL` yang diambil dari variabel repositori. Hasil build kemudian diunggah sebagai artefak bernama `app-release-apk` sehingga dapat diunduh.

   File `*.g.dart` dimasukkan ke dalam `.gitignore` karena file tersebut merupakan hasil generate dari model, bukan kode yang ditulis secara manual. Jika file tersebut ikut di-commit, riwayat Git dapat dipenuhi oleh perubahan otomatis. Selain itu, perubahan pada file hasil generate berpotensi menimbulkan konflik ketika proses merge dan dapat menyebabkan ketidaksesuaian dengan model apabila `build_runner` tidak dijalankan setelah model diubah.

   CI tetap dapat menggunakan file tersebut karena proses build akan membuatnya kembali pada setiap workflow dijalankan. Dengan begitu, file yang dihasilkan akan menyesuaikan dengan kode model terbaru. Konsekuensinya, pengguna yang melakukan clone repositori harus menjalankan `dart run build_runner build` terlebih dahulu sebelum menjalankan aplikasi. Langkah tersebut juga sudah dicantumkan pada bagian Cara Menjalankan.

## AI Disclosure

**Tools yang digunakan:**

ChatGPT (OpenAI), digunakan melalui chat untuk membantu memahami konsep, menjelaskan permasalahan yang muncul, serta mengevaluasi implementasi kode dalam proyek Flutter dan integrasi backend Django.

**Strategi prompting:**

Saya menggunakan ChatGPT dengan memberikan instruksi tugas, rubrik penilaian, potongan kode yang sedang dikerjakan, serta pesan error yang muncul. Selanjutnya, saya mengajukan pertanyaan mengenai fungsi kode, alur integrasi antara Flutter dan Django, serta penyebab terjadinya error. Saya juga meminta AI untuk memeriksa implementasi yang sudah dibuat dan memberikan masukan apakah hasilnya telah sesuai dengan instruksi dan kebutuhan tugas. Penjelasan dan saran yang diberikan digunakan sebagai bahan untuk memahami kode dan mengevaluasi hasil pekerjaan, sedangkan proses implementasi dan perubahan kode tetap saya kerjakan sendiri.

**Bagian yang dibantu AI:**

- Membantu memahami alur komunikasi antara aplikasi Flutter dan backend Django.
- Membantu menjelaskan penyebab error yang muncul selama proses pengerjaan.
- Membantu mengecek implementasi fitur, seperti login, pengiriman formulir, penghapusan data, dan logout, agar sesuai dengan instruksi serta rubrik penilaian tugas.

**Keterbatasan AI yang saya temui:**

- Penjelasan AI terkadang masih perlu disesuaikan dengan struktur kode dan konfigurasi proyek karena AI tidak selalu mengetahui keseluruhan implementasi yang sedang dikerjakan.
- Saran yang diberikan tidak selalu langsung sesuai dengan kondisi backend maupun versi package yang digunakan. Oleh karena itu, saya perlu memberikan potongan kode dan pesan error tambahan agar penjelasan yang diperoleh lebih relevan.
- Saran mengenai konfigurasi dan struktur kode tetap perlu dievaluasi agar tidak menimbulkan perubahan yang justru mengganggu implementasi fitur lainnya.

**Perbaikan manual yang saya lakukan:**

- Membuat model `Experience` menggunakan `@JsonSerializable` serta menyesuaikan field dengan serializer yang digunakan pada backend Django.
- Mengimplementasikan `ApiClient` untuk menangani permintaan GET, POST, DELETE, autentikasi token, dan logout.
- Membuat halaman daftar dan detail untuk Experience dengan menggunakan `FutureBuilder` dan `RefreshIndicator`.
- Menyesuaikan formulir Project dan membuat formulir Experience agar dapat mengirimkan data ke backend dengan autentikasi.
- Mengimplementasikan fitur penghapusan data melalui metode DELETE dengan konfirmasi sebelum data dihapus.
- Mengatur penanganan error, termasuk respons 401, 403, dan 404, agar aplikasi dapat memberikan informasi yang sesuai.
- Menyesuaikan konfigurasi backend Django agar mendukung `TokenAuthentication` dan CORS.
- Menguji fitur aplikasi secara langsung, mulai dari menampilkan daftar, membuka detail, login, menambahkan data, menghapus data, hingga logout.
- Memeriksa hasil integrasi dengan memastikan data yang dikirim melalui Flutter berhasil tersimpan dan dapat dilihat melalui website Django.
- Memperbaiki permasalahan yang ditemukan selama pengujian serta menyesuaikan tampilan aplikasi agar tetap konsisten dengan desain sebelumnya.

**Log prompting:**

**001 / 9 - Memahami alur komunikasi Flutter dan Django:** https://chatgpt.com/share/6b0c4799-d888-83ec-8448-1f8c6f284b1a Membantu saya memahami alur komunikasi antara aplikasi Flutter dan backend Django, termasuk proses pengambilan dan pengiriman data melalui API.

**002 / 9 - Memahami penyebab error:** https://chatgpt.com/share/6b0be1a9-2bf0-83ec-8b85-d0cfb3206876 Membantu saya memahami penyebab error yang muncul selama proses pengerjaan serta menjelaskan bagian kode yang berkaitan dengan error tersebut.

**003 / 9 - Mengecek implementasi login dan pengiriman formulir:** https://chatgpt.com/share/6b0c494a-0bc4-83ec-930e-038f20cc1e10 Membantu saya mengecek implementasi fitur login dan pengiriman formulir agar sesuai dengan instruksi serta rubrik penilaian tugas.

**004 / 9 - Mengecek implementasi penghapusan data dan logout:** https://chatgpt.com/share/6b0c494a-0bc4-83ec-930e-038f20cc1e10 Membantu saya mengecek implementasi fitur penghapusan data dan logout agar berjalan sesuai dengan instruksi serta rubrik penilaian tugas.

## Referensi

1. Flutter. (n.d.). *JSON and serialization*. Flutter Documentation. Diakses 29 November 2026, dari https://docs.flutter.dev/data-and-backend/serialization/json
2. Dart. (n.d.). *JsonKey class*. json_annotation API Reference, pub.dev. Diakses 29 November 2026, dari https://pub.dev/documentation/json_annotation/latest/json_annotation/JsonKey-class.html
3. Flutter. (n.d.). *FutureBuilder class*. Flutter API Reference. Diakses 29 November 2026, dari https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html
4. Django REST Framework. (n.d.). *Authentication*. Django REST Framework Documentation. Diakses 29 November 2026, dari https://www.django-rest-framework.org/api-guide/authentication/
5. Very Good Ventures. (n.d.). *Flutter package workflow*. Very Good Workflows Documentation. Diakses 29 November 2026, dari https://workflows.vgv.dev/docs/workflows/flutter_package
6. Dart. (n.d.). *build_runner*. Dart Documentation. Diakses 29 November 2026, dari https://dart.dev/tools/build_runner
7. GitHub. (n.d.). *Workflow artifacts*. GitHub Docs. Diakses 29 November 2026, dari https://docs.github.com/en/actions/concepts/workflows-and-actions/workflow-artifacts