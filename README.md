# Demo Biometric Login Flutter

Contoh aplikasi Flutter sederhana yang menampilkan alur login menggunakan biometrik (sidik jari, Face ID, atau sensor lain yang tersedia). Setelah autentikasi berhasil, pengguna diarahkan ke layar utama yang menandakan akses aman.

## Fitur Utama

- Pemeriksaan dukungan biometrik perangkat secara otomatis.
- Pemicu autentikasi biometrik dengan dialog bawaan sistem.
- Tampilan pesan kegagalan/penolakan autentikasi dan opsi coba lagi.
- Halaman konten yang hanya bisa diakses setelah autentikasi sukses, lengkap dengan tombol kunci ulang.

## Prasyarat Platform

### Android

- Minimal Android SDK 23 (Marshmallow) karena biometrik membutuhkan API tersebut.
- Pastikan perangkat/emulator memiliki sensor biometrik serta data biometrik yang tersimpan.
  - Emulator: gunakan `Settings > Security > Fingerprint` untuk menambahkan sidik jari virtual.
  - Perangkat fisik: daftarkan minimal satu sidik jari/Face Unlock.

### iOS

- Izin Face ID telah ditambahkan di `ios/Runner/Info.plist`.
- Uji pada simulator dengan fitur Touch ID/Face ID (aktifkan melalui menu `Features > Face ID/Touch ID`).

## Menjalankan Proyek

```bash
flutter pub get
flutter run
```

Saat aplikasi tampil, tekan tombol “Pindai Biometrik” (atau dialog akan muncul otomatis) untuk mengautentikasi. Jika autentikasi berhasil, layar utama akan muncul. Tekan ikon logout di kanan atas untuk mengunci kembali dan mencoba ulang.

## Sumber Belajar Lanjutan

- [local_auth package](https://pub.dev/packages/local_auth)
- [Panduan Keamanan Flutter](https://docs.flutter.dev/data-and-backend/state-mgmt/options#security)
