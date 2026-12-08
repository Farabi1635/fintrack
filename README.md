## Tentang aplikasi

FINTRACK membantu Anda mencatat pemasukan dan pengeluaran, melihat saldo, dan membaca laporan keuangan dari hari ke hari, bulan ke bulan, sampai tahun ke tahun.

- **Tanpa login dan tanpa registrasi.** Buka aplikasi, langsung pakai.
- **Tanpa internet.** Tidak memakai Firebase, server, maupun database online.
- **Data aman di perangkat Anda.** Semua tersimpan lokal (SQLite) dan tidak dikirim ke mana pun.
- **Satu codebase Flutter** untuk Android dan iOS.

**Versi saat ini: 1.1.0**

## Fitur

### Beranda
- Sapaan, logo, dan total saldo (bisa disembunyikan).
- Ringkasan pemasukan dan pengeluaran dengan filter **Hari, Minggu, Bulan, Tahun**.
- Grafik batang pemasukan vs pengeluaran.
- Tombol cepat tambah pemasukan dan pengeluaran.
- Lima transaksi terbaru.

### Transaksi
- Tambah, ubah, dan hapus transaksi (nominal, kategori, tanggal, catatan).
- Nominal diformat Rupiah otomatis, dengan validasi input.
- Pencarian, filter jenis, filter kategori, dan filter rentang tanggal.
- Daftar dikelompokkan per tanggal. Geser ke kiri untuk menghapus.
- Kategori bisa ditambah, diubah, dan dihapus. Transaksi dari kategori yang dihapus dipindahkan ke "Lainnya".

### Kalkulator
- Operasi `+ − × ÷`, persen, koma desimal, tombol `000`, dan hapus satu karakter.
- Hasil sementara tampil saat mengetik.
- Hasil bisa langsung dijadikan **pemasukan** atau **pengeluaran**, dengan nominal terisi otomatis di form transaksi.

### Laporan
- Empat mode periode: **Tanggal, Bulan, Tahun, dan Rentang** (dari tanggal A sampai B, dengan tombol cepat 30 hari terakhir, 3 bulan terakhir, dan tahun ini).
- Panah kiri dan kanan untuk berpindah ke periode sebelumnya. Ketuk judul periode untuk melompat langsung ke bulan atau tahun tertentu.
- Ringkasan: pemasukan, pengeluaran, selisih, jumlah transaksi, saldo awal, dan saldo akhir periode.
- Grafik batang otomatis per hari, per bulan, atau per tahun.
- Diagram lingkaran terpisah untuk pemasukan dan pengeluaran per kategori.
- Daftar transaksi lengkap per tanggal, dengan total masuk dan keluar tiap hari.
- **Ekspor PDF** (dengan logo) dan **ekspor CSV** sesuai periode yang sedang dilihat.

### Pengaturan
- Nama pengguna dan saldo awal.
- Mode tampilan: Sistem, Terang, atau Gelap.
- Kelola kategori.
- **Backup** data ke file JSON dan **restore** dari file JSON.
- Ekspor semua transaksi ke CSV.
- Hapus seluruh data dan informasi aplikasi.

### Aturan warna
- **Hijau = pemasukan, merah = pengeluaran**, di semua tempat angka muncul: beranda, transaksi, kalkulator, laporan, dan PDF. Tanda `+` dan `-` tetap ditampilkan.
- Biru dipakai sebagai warna identitas: logo, tombol utama, menu, dan pilihan yang aktif.
- Latar halaman dan kartu netral (putih atau abu), baik di mode terang maupun gelap.

## Cara kerja perhitungan saldo

```
Saldo akhir = Saldo awal + Total pemasukan - Total pengeluaran
```

- Semua nominal disimpan sebagai **bilangan bulat Rupiah**, sehingga tidak ada kesalahan pembulatan desimal.
- Mengubah atau menghapus transaksi langsung memperbarui saldo.
- Saldo awal dan akhir pada Laporan dihitung per periode yang dipilih.

## Backup dan restore

Backup berupa satu file `.json` berisi transaksi, kategori, dan pengaturan.

Saat restore, aplikasi akan:
1. Memeriksa bahwa file adalah backup FINTRACK versi yang didukung.
2. Memeriksa struktur dan isi semua data (jenis, nominal, tanggal, kategori).
3. Meminta konfirmasi, karena data yang ada akan **diganti**.
4. Mengganti data dalam satu proses. Jika gagal, data lama tidak berubah.

Simpan file backup di tempat yang aman, misalnya Google Drive atau penyimpanan eksternal, agar tetap ada saat HP hilang atau diganti.

## Teknologi

| Kebutuhan | Paket |
|---|---|
| Framework | Flutter dan Dart |
| Database lokal | `sqflite` |
| Pengaturan sederhana | `shared_preferences` |
| State | `provider` |
| Grafik | `fl_chart` |
| PDF | `pdf` |
| Simpan dan pilih file | `file_picker` |
| Format tanggal dan Rupiah | `intl` |

## Struktur proyek

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── services/      backup, ekspor PDF/CSV, simpan file
│   ├── state/         state aplikasi dan perhitungan saldo
│   ├── theme/         warna dan tema terang/gelap
│   ├── utils/         format Rupiah, ikon kategori
│   └── widgets/       logo, kartu, baris transaksi
├── database/          akses SQLite dan model data
└── features/
    ├── splash/        layar pembuka
    ├── home/          navigasi 5 menu
    ├── dashboard/     beranda
    ├── transactions/  daftar dan form transaksi
    ├── calculator/    kalkulator
    ├── categories/    pengelolaan kategori
    ├── reports/       laporan
    └── settings/      pengaturan
test/                  tes unit (saldo dan validasi backup)
tool/make_icon.py      pembuat ikon aplikasi dari logo FINTRACK
.github/workflows/     build otomatis lewat GitHub Actions
```

## Mengunduh APK (Android)

APK dibuat otomatis oleh GitHub Actions.

1. Buka tab **Actions** di repo ini.
2. Pilih run terbaru yang berstatus hijau.
3. Di bagian **Artifacts** paling bawah, unduh `fintrack-apk`.
4. Ekstrak file zip-nya, lalu pasang `app-release.apk` di HP.

Saat memasang, Android akan meminta izin **Install dari sumber tidak dikenal**. Jika sebelumnya sudah ada versi lama, hapus dulu atau pastikan nomor build lebih tinggi agar bisa menimpa.

> APK dari Actions ditandatangani dengan kunci debug. Cocok untuk dipakai dan dibagikan langsung, tetapi **belum bisa diunggah ke Google Play Store**. Untuk Play Store, gunakan `flutter build appbundle --release` dengan keystore milik Anda sendiri.

## Menjalankan di komputer sendiri

Kebutuhan: Flutter SDK (channel stable), Android Studio atau Android SDK, dan Python 3 dengan Pillow untuk membuat ikon.

```bash
# 1. Buat folder platform (sekali saja, tidak menimpa lib/ dan pubspec.yaml)
flutter create --org com.fintrack --project-name fintrack --platforms=android,ios .

# 2. Pasang dependency
flutter pub get

# 3. Buat ikon aplikasi dari logo FINTRACK
pip install pillow
python tool/make_icon.py
dart run flutter_launcher_icons

# 4. Jalankan
flutter run
```

Ikon iOS dimatikan di `pubspec.yaml` (`ios: false`). Ubah menjadi `true` jika Anda membangun untuk iOS.

Untuk menguji dan menganalisis kode:

```bash
flutter analyze
flutter test
```

## Membuat Release di GitHub

1. Pastikan versi di `pubspec.yaml` dan di halaman Pengaturan sudah sesuai (misalnya `1.1.0+2`).
2. Unduh `app-release.apk` dari Actions.
3. Buka **Releases → Create a new release**, buat tag `v1.1.0`, lalu seret APK ke kotak lampiran.
4. Klik **Publish release**.

## Riwayat versi

| Versi | Perubahan |
|---|---|
| 1.1.0 | Tema dan logo biru, angka hijau dan merah, laporan per tanggal/bulan/tahun/rentang, kalkulator sebagai menu ke-5, logo di dalam aplikasi dan di PDF, ikon aplikasi baru |
| 1.0.0 | Versi awal: dashboard, transaksi, kategori, laporan bulanan, ekspor PDF dan CSV, backup dan restore |

## Keterbatasan saat ini

- Mata uang hanya Rupiah (IDR).
- Font memakai font bawaan sistem (belum dibundel).
- Build otomatis baru untuk Android. Kode ditulis kompatibel dengan iOS, tetapi build dan pengujian iOS belum dilakukan.
- Tidak ada sinkronisasi antarperangkat. Pindah HP dilakukan lewat backup dan restore.

## Privasi

FINTRACK tidak mengumpulkan, mengirim, atau menyimpan data Anda di server mana pun. Semua data hanya ada di perangkat Anda dan di file backup yang Anda simpan sendiri.
