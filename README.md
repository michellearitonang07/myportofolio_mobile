# MyPortfolio Mobile

Aplikasi Flutter sederhana untuk menampilkan identitas dan menu portofolio
Michelle Yuyun Margarethy Aritonang. Proyek ini melanjutkan ekosistem portofolio
pribadi yang sebelumnya dibuat untuk web Django. Aplikasi mobile ini merupakan
proyek Flutter terpisah dan belum terhubung ke API Django.

## Identitas

- **Nama:** Michelle Yuyun Margarethy Aritonang
- **NPM:** 2506656961
- **Kelas PBP:** C

## Teknologi dan fitur

- Flutter dan Dart dengan Material 3.
- Tema indigo dan amber.
- Tiga `InfoCard` untuk NPM, nama lengkap, dan kelas.
- Tujuh `ItemCard` berwarna berbeda: About, Education, Skills, Projects,
  Experience, Tambah Proyek, dan Logout.
- Setiap menu menampilkan `SnackBar` dengan nama tombol yang ditekan.
- Layout menyesuaikan lebar layar dan halaman dapat digulir pada layar kecil.

Tambah Proyek dan Logout merupakan demonstrasi interaksi sesuai cakupan tugas;
keduanya belum membuat atau menghapus data dan tidak menjalankan autentikasi.

## Struktur utama

```text
lib/
  main.dart       # Bootstrap, MyApp, MaterialApp, dan tema aplikasi
  menu.dart       # MyHomePage, data ItemHomepage, InfoCard, dan ItemCard
test/
  widget_test.dart
```

`main.dart` memanggil `runApp(const MyApp())` dan mengatur judul, tema Material
3, serta halaman awal. `menu.dart` berisi tampilan halaman utama, model menu,
komponen kartu identitas, dan kartu interaktif. Warna setiap kartu disimpan pada
`ItemHomepage.color`, sehingga `ItemCard` tidak memerlukan percabangan berdasarkan
nama menu.

## Menyiapkan dan menjalankan

Pastikan Flutter SDK tersedia, lalu dari root proyek jalankan:

```bash
flutter pub get
flutter run -d chrome
```

Untuk Android, sambungkan perangkat atau jalankan emulator, lihat ID yang
tersedia dengan `flutter devices`, lalu jalankan:

```bash
flutter run -d <device-id>
```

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
