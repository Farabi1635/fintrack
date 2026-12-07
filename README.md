# FINTRACK — Manage Money, Live Better.

## Menjalankan (pertama kali)
1. Pastikan Flutter SDK >= 3.22 terpasang (`flutter doctor`).
2. Di folder ini jalankan, **sekali saja**, untuk membuat folder `android/` dan `ios/`:
   `flutter create --org com.fintrack --project-name fintrack --platforms=android,ios .`
   (file `lib/` dan `pubspec.yaml` milik Anda tidak akan ditimpa)
3. `flutter pub get`
4. `dart run flutter_launcher_icons`   (membuat app icon dari assets/branding/app_icon.png)
5. `flutter run`

## Branding
assets/branding: app_icon.svg/png, mark_transparent.svg, logo_light.svg, logo_dark.svg

## Fitur per tahap
- Tahap 1: branding (assets/branding), design system (core/theme), skema SQLite, struktur folder.
- Tahap 2: dashboard, CRUD transaksi, kategori, saldo awal, pengaturan.
- Tahap 3: pencarian/filter/pengelompokan, grafik (bar & pie), laporan bulanan, ekspor PDF & CSV.
- Tahap 4: backup/restore JSON (tervalidasi, atomik), hapus data, tema, tes unit.

## Pengujian
`flutter analyze` lalu `flutter test` (test/fintrack_test.dart: saldo & validasi backup).

## Rilis Android
1. Buat keystore: `keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Buat `android/key.properties` dan atur `signingConfigs` di `android/app/build.gradle`.
3. Ubah label aplikasi di `android/app/src/main/AndroidManifest.xml` menjadi `FINTRACK`.
4. `flutter build apk --release` (APK) atau `flutter build appbundle --release` (AAB untuk Play Store).

## Rilis iOS (butuh Mac + Xcode)
1. `open ios/Runner.xcworkspace`, atur Team, Bundle Identifier, dan `CFBundleDisplayName` = FINTRACK.
2. `flutter build ipa --release`, lalu unggah lewat Xcode Organizer / Transporter.
3. Backup/restore memakai pemilih file sistem sehingga tidak butuh izin storage tambahan.
