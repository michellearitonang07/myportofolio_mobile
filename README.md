[![CI](https://github.com/michellearitonang07/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/michellearitonang07/myportofolio_mobile/actions/workflows/main.yaml)

# MyPortfolio Mobile

Aplikasi Flutter sederhana untuk menampilkan identitas dan menu portofolio
Michelle Yuyun Margarethy Aritonang. Proyek ini melanjutkan ekosistem portofolio
pribadi yang sebelumnya dibuat untuk web Django. Aplikasi Flutter terhubung ke
DRF untuk fitur Projects dan Experience, dengan autentikasi token dari Tutorial
10. Form Education tetap menjadi form lokal dan tidak dipetakan ke Experience.

## Identitas

- **Nama:** Michelle Yuyun Margarethy Aritonang
- **NPM:** 2506656961
- **Kelas PBP:** C

## Teknologi dan fitur

- Flutter dan Dart dengan Material 3.
- Tema indigo dan amber.
- Tiga `InfoCard` untuk NPM, nama lengkap, dan kelas.
- Delapan `ItemCard` berwarna berbeda: About, Education, Skills, Projects,
  Experience, Tambah Proyek, Tambah Edukasi, dan Logout.
- Form tambah proyek dan edukasi dengan validasi serta ringkasan pada dialog.
- Drawer bersama untuk navigasi Home, Add Project, Experience, dan Add Education.
- Daftar Projects dan Experience publik, detail Experience, pembuatan Project
  dan Experience dengan token, login, dan logout.
- Setiap menu menampilkan `SnackBar` dengan nama tombol yang ditekan.
- Layout menyesuaikan lebar layar dan halaman dapat digulir pada layar kecil.

Form Education mempertahankan validasi Tugas 8 dan menampilkan ringkasan lokal.
Form itu tidak menyimpan Education ke Django. Form Experience adalah layar baru
untuk Assignment 9 yang mengikuti field writable ExperienceSerializer.

## Struktur utama

```text
lib/
  main.dart                 # Bootstrap, MyApp, MaterialApp, dan tema aplikasi
  config.dart               # API_BASE_URL untuk backend Django REST Framework
  models/
    project.dart            # Model JSON Projects
    experience.dart         # Model JSON ExperienceSerializer
  services/
    api_client.dart         # GET/POST Projects dan Experience, login, logout
    auth_state.dart         # Status sesi token dalam memori
  screens/
    menu.dart               # MyHomePage, data ItemHomepage, dan InfoCard
    project_form.dart       # Form proyek dari Tutorial 09
    project_list_screen.dart # Daftar Projects dari API
    project_detail_screen.dart # Detail Project
    experience_list_screen.dart # Daftar Experience dari API
    experience_detail_screen.dart # Detail seluruh field ExperienceSerializer
    experience_form_screen.dart # Form Assignment 9 untuk membuat Experience
    login_screen.dart       # Login token
    education_form.dart     # Form edukasi untuk Tugas 8
  widgets/
    left_drawer.dart        # Drawer bersama antarhalaman
    project_card.dart       # ItemCard dan navigasi kartu
test/
  widget_test.dart
  models/                   # Tes parsing/serialisasi model
  services/                 # Tes ApiClient dan AuthState
```

`main.dart` memanggil `runApp(const MyApp())` dan mengatur judul, tema Material
3, serta halaman awal. `screens/menu.dart` berisi halaman utama, model menu, dan
komponen kartu identitas. `widgets/project_card.dart` merender kartu dan
menangani navigasi kartu yang memiliki tujuan halaman. `widgets/left_drawer.dart`
dipakai oleh halaman Home dan formulir.

## Menyiapkan dan menjalankan

Pastikan Flutter SDK tersedia, lalu dari root proyek jalankan:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk Android emulator, jalankan:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Jika memakai perangkat fisik, ganti `API_BASE_URL` dengan alamat backend lokal
yang dapat dijangkau perangkat tersebut.

Pemeriksaan kode dan widget tests:

```bash
dart format lib test
flutter analyze
flutter test
```

## Progres

### Tutorial 08

Proyek Flutter yang sama digunakan sebagai kelanjutan Tutorial 08. Pemisahan
`main.dart` dan `menu.dart`, `MyHomePage` berbasis `StatelessWidget`, `InfoCard`,
model `ItemHomepage`, `ItemCard`, menu portofolio, dan umpan balik `SnackBar`
sudah menjadi dasar sebelum pekerjaan Tugas 7.

### Individual Assignment 7

Aplikasi menampilkan identitas pemilik sesuai ketentuan tugas. Menu portofolio
yang sudah ada dipertahankan, kemudian Tambah Proyek dan Logout ditambahkan
sebagai contoh aksi. Layout kartu identitas dan grid menu dibuat menyesuaikan
layar kecil dan lebar. Bagian refleksi dan disclosure penggunaan AI tersedia di
bawah ini.

### Individual Assignment 8

Kartu Tambah Edukasi dan opsi Add Education membuka form edukasi. Karena proyek
Django tidak memiliki model database Education, field form mengikuti data statis
di bagian Education pada template portofolio: institusi, program/fakultas,
jenjang/kualifikasi, dan periode. Periode disimpan sebagai teks agar bisa
menuliskan format yang ada pada portofolio, seperti `2025 — Sekarang` atau
`Lulus 2025`. Form memvalidasi field wajib dan menampilkan ringkasan input dalam
dialog; data tidak disimpan ke backend.

### Tugas 7

#### 1. Widget Tree

Widget tree adalah susunan widget yang membentuk antarmuka Flutter. Widget
parent mengandung satu atau beberapa child; parent menentukan bagaimana
child ditempatkan, diberi ukuran, dan disusun. Pada aplikasi ini, pohon dimulai
dari `MyApp` yang mengembalikan `MaterialApp`, lalu halaman `MyHomePage`
mengembalikan `Scaffold`. Di dalam `Scaffold`, `AppBar` menampilkan judul dan
`SingleChildScrollView` menampung `Column` berisi kartu identitas, teks sambutan,
dan grid menu. `InfoCard` serta `ItemCard` menguraikan bagian-bagian tersebut
menjadi widget yang dapat digunakan ulang.

#### 2. Widget yang Digunakan

Berikut widget yang dipakai langsung oleh aplikasi dan perannya:

| Widget | Fungsi dalam aplikasi |
| --- | --- |
| `MyApp` dan `MyHomePage` | Widget khusus berbasis `StatelessWidget` untuk root aplikasi dan halaman portofolio. |
| `MaterialApp` | Menyediakan konfigurasi aplikasi Material, judul, tema, dan halaman awal. |
| `Scaffold` | Menyusun kerangka halaman dengan app bar dan area konten. |
| `AppBar` | Menampilkan judul MyPortfolio di bagian atas halaman. |
| `SingleChildScrollView` | Mengizinkan konten halaman bergulir vertikal saat lebih tinggi daripada layar. |
| `LayoutBuilder` | Memilih susunan kartu identitas dan jumlah kolom berdasarkan lebar yang tersedia. |
| `Column` dan `Row` | Menyusun kartu identitas secara vertikal di layar sempit dan horizontal di layar lebar; juga menyusun isi kartu. |
| `Expanded` | Membagi lebar yang tersedia secara merata untuk kartu identitas pada layar lebar. |
| `InfoCard` | Widget khusus untuk menampilkan label dan isi satu kartu identitas. |
| `Card` dan `Container` | Memberi permukaan kartu identitas dan area isi yang memiliki padding. |
| `Padding` dan `SizedBox` | Mengatur jarak dalam kartu dan jarak antar elemen. |
| `Text` | Menampilkan judul, identitas, sambutan, label menu, dan pesan `SnackBar`. |
| `Center` dan `ConstrainedBox` | Memusatkan grid dan membatasi lebar maksimum grid pada layar besar. |
| `GridView.count` | Menyusun kartu menu dalam grid dengan jumlah kolom responsif. |
| `ItemCard` | Widget khusus untuk sebuah kartu menu yang dapat ditekan. |
| `Material` dan `InkWell` | Memberi warna dan bentuk kartu serta menangani ketukan dengan efek interaksi Material. |
| `Icon` | Menampilkan ikon yang terkait dengan setiap menu. |
| `SnackBar` | Menampilkan pesan sementara setelah kartu menu ditekan. |

`ScaffoldMessenger.of(context)` dipakai untuk menutup `SnackBar` sebelumnya dan
menampilkan pesan baru. API tersebut digunakan melalui `BuildContext`; ia tidak
dibuat sebagai widget secara langsung di kode halaman.

#### 3. MaterialApp

`MaterialApp` menyiapkan layanan dan konfigurasi dasar aplikasi bergaya Material,
seperti tema, navigasi, judul, dan halaman awal. Widget ini umum menjadi root
karena menyediakan konteks Material yang dibutuhkan banyak komponen Flutter.
Di proyek ini, `MyApp` mengatur judul `MyPortfolio`, tema Material 3 berbasis
indigo dengan aksen amber, dan `MyHomePage` sebagai halaman awal.

#### 4. StatelessWidget vs StatefulWidget

`StatelessWidget` cocok untuk UI yang ditentukan oleh konfigurasi dan data yang
diterima, tanpa perubahan state lokal selama widget berjalan. `StatefulWidget`
digunakan ketika tampilan perlu diperbarui akibat state yang berubah, misalnya
form yang sedang diedit atau status login. `MyHomePage`, `InfoCard`, dan
`ItemCard` pada aplikasi ini bersifat stateless: data identitas dan daftar menu
tetap, sedangkan penekanan kartu hanya meminta `ScaffoldMessenger` menampilkan
pesan sementara. Jika kelak halaman Tambah Proyek memiliki form yang menyimpan
input atau proses login mengubah status pengguna, bagian tersebut dapat
membutuhkan `StatefulWidget` atau pengelolaan state lain.

#### 5. BuildContext

`BuildContext` merujuk pada posisi sebuah widget di dalam widget tree. Melalui
konteks, widget dapat mencari layanan atau konfigurasi yang disediakan ancestor,
seperti tema dan `ScaffoldMessenger`. Pada `build` di `MyHomePage`,
`Theme.of(context).colorScheme` mengambil warna tema untuk `AppBar`. Pada
`ItemCard`, `ScaffoldMessenger.of(context)` menemukan messenger terdekat agar
pesan dapat ditampilkan pada `Scaffold` yang sesuai. Ketersediaan ancestor
tersebut bergantung pada posisi widget di tree.

#### 6. Hot Reload vs Hot Restart

Hot reload memasukkan perubahan kode yang didukung ke aplikasi yang sedang
berjalan dan memperbarui tampilan tanpa mengulang seluruh aplikasi. Umumnya,
state yang sedang ada tetap dipertahankan. Hot restart menjalankan ulang aplikasi
dari awal sehingga state runtime direset. Hot restart diperlukan ketika perubahan
tidak dapat diterapkan dengan hot reload, seperti perubahan tertentu pada
inisialisasi global atau struktur state. Perubahan native seperti konfigurasi
plugin atau kode Android/iOS mungkin memerlukan full restart atau build ulang.
Kebutuhannya bergantung pada jenis perubahan dan pesan dari Flutter tool.

### Tugas 8

#### 1. Navigasi

`Navigator.push()` menambahkan route baru di atas route yang sedang aktif,
sehingga tombol kembali menutup halaman baru dan kembali ke halaman sebelumnya.
Kartu Tambah Edukasi menggunakan `push()` untuk membuka
`EducationFormPage`, jadi halaman Home tetap berada di bawahnya. `pushReplacement()`
mengganti route yang aktif; opsi Home pada `LeftDrawer` menggunakannya untuk
mengganti halaman formulir dengan `MyHomePage`. `Navigator.pop()` mengeluarkan
route teratas dari stack, misalnya ketika pengguna menutup dialog edukasi.

#### 2. Struktur Halaman dan Tema

Home dan `EducationFormPage` masing-masing memakai `Scaffold` sebagai kerangka,
`AppBar` sebagai judul halaman, dan `LeftDrawer` yang sama untuk navigasi.
Kesamaan susunan tersebut membuat pengguna menemukan menu pada tempat yang sama
di kedua halaman. Warna indigo dipakai pada `AppBar` formulir edukasi dan
`DrawerHeader`; halaman Home memakai warna primer dari tema indigo yang disetel
di `MyApp`. Form proyek Tutorial 09 juga memakai indigo pada `AppBar` dan tombol.

#### 3. Pemilihan Layout

Form dibungkus `SingleChildScrollView` dengan `Column`, sehingga pengguna dapat
menggulir semua field dan tombol Simpan pada layar ponsel atau ketika keyboard
mengurangi tinggi ruang yang tersedia. Setiap field memakai `Padding` 8 untuk
jarak yang konsisten; susunan `Column` membuat label dan field mudah dipindai
secara vertikal. `Scaffold` menyesuaikan area konten terhadap keyboard, sementara
scroll view menjaga tombol Simpan tetap dapat dijangkau.

#### 4. Validasi Form

`GlobalKey<FormState>` memberi akses ke state `Form` yang sedang ditampilkan.
Setiap `TextFormField` memiliki `validator` yang menolak nilai kosong atau hanya
berisi spasi. Saat tombol Simpan ditekan, `validate()` menjalankan seluruh
validator dan menampilkan pesan pada field yang tidak lolos. Dialog ringkasan
hanya dibuka jika semua validator mengembalikan `null`. Contohnya, institusi
berisi tiga spasi ditolak sebagai kosong. Memilih keyboard teks yang tepat hanya
membantu cara pengguna memasukkan data; hal itu tidak menjamin nilainya memenuhi
aturan, karena pengguna masih dapat mengirim teks kosong atau whitespace.

## AI Disclosure

ChatGPT membantu merumuskan brief kerja dan menyusun checklist berdasarkan PDF,
konteks proyek Tutorial 08, kebutuhan pengujian, dokumentasi, dan batasan Git.
Codex membantu audit repository, implementasi kartu aksi Tambah Proyek dan Logout,
penyesuaian layout responsif, penyusunan widget tests, serta dokumentasi pada
sesi pengerjaan ini. Perubahan tetap mengacu pada kode proyek dan ketentuan PDF.

### Log prompting

| Tahap | Tool AI | Tujuan | Bagian yang dibantu |
| --- | --- | --- | --- |
| Penyusunan brief | ChatGPT | Merangkum PDF, konteks Tutorial 08, identitas, serta langkah implementasi dan verifikasi. | Brief tugas dan checklist. |
| Audit dan implementasi | Codex | Memeriksa repository, mempertahankan fitur lama, dan melengkapi kebutuhan yang belum tersedia. | Kartu aksi, layout responsif, dan widget tests. |
| Dokumentasi dan review | Codex | Menyusun refleksi dan disclosure, lalu meninjau hasil serta menjalankan pemeriksaan yang tercatat di bawah. | README, analyzer, tests, dan pemeriksaan runtime jika tersedia. |
| Individual Assignment 8 | ChatGPT dan Codex | Mencocokkan requirement Tugas 8 dengan proyek yang sudah menyelesaikan Tutorial 09 serta menjaga batasan tanpa backend. | Field Education, navigasi kartu/drawer, validasi, ringkasan dialog, tes, refleksi, dan pembaruan disclosure. |

Untuk menentukan field edukasi, Codex memeriksa `main/models.py` pada proyek
Django lama tanpa mengubahnya. Tidak ditemukan model Education; data yang tersedia
adalah entri statis pada template. Karena itu, form memakai institusi,
program/fakultas, jenjang/kualifikasi, dan periode yang tampak pada data tersebut.
Implementasi dibantu Codex dan diperiksa melalui formatter, analyzer, widget
tests, serta peluncuran Chrome. Tes awal menangkap overflow DrawerHeader dan
dropdown proyek yang terlalu lebar; perbaikannya adalah membuat header dapat
di-scroll dan dropdown mengisi lebar form. Pemeriksaan visual manual di browser
tidak dilakukan, dan tidak ada edit manual oleh pemilik yang dicatat pada sesi ini.

### Evaluasi kritis

Kode yang dibuat dengan bantuan AI tetap perlu diperiksa karena kode yang lolos
analisis sintaks masih dapat memiliki masalah ukuran, keterbacaan, atau interaksi
di layar tertentu. Widget tests membantu menangkap regresi, tetapi tidak selalu
menggantikan pemeriksaan visual dan interaksi pada browser atau perangkat fisik.
Karena itu, hasil `flutter analyze`, widget tests, dan pemeriksaan runtime
dilaporkan terpisah sesuai yang benar-benar dijalankan. Tidak ada perubahan
manual tambahan oleh pemilik yang dicatat selama sesi ini; perubahan implementasi
di sesi ini dibuat dengan bantuan Codex.

## Catatan pengujian

### Tutorial 9 / Tugas 7

Verifikasi yang telah dijalankan pada proyek ini:

- `dart format lib test` — berhasil; tiga file Dart telah diformat.
- `flutter pub get` — berhasil.
- `flutter analyze` — berhasil, `No issues found!`.
- `flutter test` — berhasil; 3 grup widget tests lulus.
- `flutter devices` — mendeteksi Chrome dan macOS; tidak ada emulator atau
  perangkat Android yang terhubung.
- `flutter run -d chrome --web-port 8765` — aplikasi mulai berjalan dan
  tersambung ke Flutter debug service di Chrome. Pemeriksaan visual manual
  melalui kontrol UI belum dapat dilakukan karena izin Accessibility dan
  Screen Recording macOS untuk Computer Use masih tertunda.

### Individual Assignment 8

- Flutter `3.47.9`; `material_ui` ditambahkan sesuai jalur kompatibilitas pada
  Tutorial 9.
- `flutter pub get` — berhasil.
- `dart format lib test` — berhasil; 7 file Dart sudah terformat.
- `flutter analyze` — berhasil, `No issues found!`.
- `flutter test` — berhasil; 10 grup widget tests lulus, mencakup regresi form
  proyek, kartu dan drawer edukasi, validasi, dialog, navigasi, serta scroll.
- `flutter run -d chrome --web-port 8767` — aplikasi mulai berjalan dan
  tersambung ke Flutter debug service. Pemeriksaan tampilan/interaksi visual
  manual masih perlu dilakukan.
- Form edukasi didasarkan pada informasi statis di template Django karena tidak
  ditemukan model database Education. Proyek Django tidak diubah.

### Assignment 9

#### Status implementasi

Tutorial 10 tetap menyediakan integrasi Projects, login token, logout, dan
penanganan sesi. Untuk Assignment 9, aplikasi mengambil Experience dari endpoint
DRF yang sudah ada, membuka halaman detail lengkap, dan menyediakan form baru
untuk membuat Experience. `ExperienceFormScreen` mengikuti field writable
`ExperienceSerializer`: `title`, `description`, `category`, `thumbnail`, dan
`ended_at`. ID, waktu mulai, label kategori, dan nilai bintang dibaca dari API
dan tidak dikirim saat POST.

Form `EducationFormPage` dari Assignment 8 tetap tidak berubah dan tetap lokal.
Form Experience ini merupakan layar baru untuk Assignment 9 berdasarkan
serializer Django; ia bukan perubahan atau pemetaan form Education. GET daftar
Experience bersifat publik. `TokenAuthentication` ditambahkan pada view daftar/
buat Experience dengan tetap mempertahankan `SessionAuthentication` dan
permission yang sudah ada: POST hanya diterima dari superuser pemilik portofolio.
Endpoint detail dan bintang Experience tidak diubah.

Repo Django: [myportofolio](https://github.com/michellearitonang07/myportofolio).
Konfigurasi Django menyebut host `michelle-yuyun-myportofolio.pbp.cs.ui.ac.id`;
status aktifnya belum diverifikasi pada sesi ini.

#### Setup Flutter dan API lokal

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

#### Pertanyaan reflektif

1. `@JsonSerializable(fieldRename: FieldRename.snake)` memetakan properti Dart
   seperti `categoryLabel` dan `startedAt` ke key `category_label` dan
   `started_at` pada `ExperienceSerializer`. Field yang hanya dibaca, seperti
   `id`, `categoryLabel`, dan data bintang, memakai `includeToJson: false` agar
   POST hanya mengirim nilai yang dapat ditulis. `Project` menggunakan pola yang
   sama untuk `tech_stack` dan ID server.
2. `ExperienceListScreen` membuat Future di `initState()` supaya rebuild tidak
   memulai request baru. Future baru hanya dibuat saat pengguna menyegarkan
   daftar atau setelah form berhasil membuat entri. `ApiException` membawa
   status dan pesan kegagalan, sehingga layar dapat membedakan error dari daftar
   kosong dan menawarkan percobaan ulang.
3. `SessionAuthentication` memakai sesi/cookie dan tetap tersedia untuk website
   Django. `TokenAuthentication` membaca header `Authorization: Token <key>`
   yang dikirim Flutter. Untuk Assignment 9, token ditambahkan hanya pada view
   daftar/buat Experience; GET tetap publik dan aturan izin POST tetap berlaku.
4. Job `build` memakai `very_good_workflows` untuk menjalankan setup code
   generation, pemeriksaan format, analisis, dan tes dengan batas coverage nol.
   Job `build_apk` menunggu `build`, lalu menyiapkan Flutter stable, menjalankan
   code generation, membangun APK release, dan mengunggah artifact
   `app-release-apk`. File `.g.dart` diabaikan Git karena dibuat otomatis; CI
   menghasilkan ulang file tersebut sebelum analisis dan build. Status run
   GitHub remote belum diverifikasi untuk perubahan lokal ini.

#### AI Disclosure Assignment 9

ChatGPT membantu menyusun checklist dari instruksi tugas. Codex memeriksa commit
Assignment 8 dan Assignment 6, lalu mencocokkan form Assignment 8, model, route,
permission, dan `ExperienceSerializer` yang benar-benar tersedia. Atas arahan
Assignment 9, Codex membuat layar Experience terpisah dan perubahan minimal pada
autentikasi endpoint Experience. Codex juga menulis tes model/API/widget dan
memperbarui README. Field dan URL tidak ditebak; field form mengikuti serializer.
Form Education tidak dipetakan ke Experience. Pemeriksaan lokal meliputi kode,
tes, analyzer, dan build APK. Deployment aktif, pemeriksaan visual di perangkat,
dan run GitHub Actions remote belum diverifikasi.

#### Verifikasi lokal

- `flutter pub get` — berhasil.
- `dart run build_runner build --delete-conflicting-outputs` — berhasil; model
  Experience menghasilkan kode JSON. Versi build runner yang terpasang memberi
  peringatan bahwa opsi `--delete-conflicting-outputs` diabaikan.
- `dart format lib test` dan pemeriksaan `--set-exit-if-changed` — berhasil.
- `flutter analyze` — berhasil, tanpa isu.
- `flutter test` — berhasil; 34 tes lulus, termasuk parse/serialize Experience,
  GET publik, detail, validasi form, login, POST token, refresh daftar, serta
  pemulihan sesi setelah respons 401.
- `flutter build apk --release` — berhasil; APK release berukuran 51,7 MB di
  `build/app/outputs/flutter-apk/app-release.apk`.
- `python manage.py test main` — berhasil; 95 tes lulus, 19 dilewati, dan
  pemeriksaan sistem Django tidak menemukan isu.

Tes API dan Flutter memakai klien/mock lokal; belum ada permintaan ke deployment
aktif dan integrasi end-to-end belum diverifikasi. GitHub Actions remote juga
belum dijalankan untuk perubahan lokal ini.
