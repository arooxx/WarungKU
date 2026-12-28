# WarungKU POS — Aplikasi Kasir & Manajemen Stok UMKM

Aplikasi kasir (*Point of Sale*), pencatatan harga modal (HPP) & laba bersih, manajemen stok (termasuk penjualan eceran/satuan & scan barcode kamera), dan pembayaran Cash/QRIS untuk mitra **Warung Berkah** menggunakan **Flutter Multi-Platform (Android & Web)**.

## Tim Pengembang (Kelompok 4 Anggota)
| No | Nama Lengkap | NIM | GitHub | Peran |
| :--- | :--- | :--- | :--- | :--- |
| 1 | **Muhamad Nur Awaludin** | 20240810073 | `@arooxx` | Ketua, Penghubung Mitra (Warung Berkah) & Manajemen Admin |
| 2 | **Denis Saputra** | 20240810044 | `@DenisSaputra-arch` | Perancang UI/UX, Tema Warna, Aset Visual HD & Autentikasi |
| 3 | **Pasha Naya Pratama** | 20240810099 | `@pashapratama` | Pengembang Modul Kasir POS, Scan Kamera, QRIS & Struk |
| 4 | **Muhammad Rafly Azzaky** | 20240810084 | `@rafliazzaky` | Pengembang Data, Inventaris HPP/Laba, Laporan PDF & Pengujian |

## Fitur Utama
- **Splash & Autentikasi Multi-Peran**: Pemilik Warung (akses penuh HPP, laba, laporan, pegawai) & Pegawai/Kasir (kasir & riwayat shift), Daftar Pemilik/Pegawai (`Menunggu Persetujuan`), `Lupa Password`, serta **Ganti Foto Profil & Ganti Password**.
- **Kasir (POS) & Mode Offline**: Katalog kategori (`Semua`, `Minuman`, `Makanan`, `Sembako`, `Obat`, `Rokok`), **Pilih Satuan (Ecer / Renceng)**, **Input Manual Keranjang (`+ Manual` & ketuk qty)**, pencarian kosong (`Produk Belum Terdaftar`), serta simulasi **Mode Offline** beserta antrean sinkronisasi transaksi tunai.
- **Scan Barcode Kamera Live & Flash**: Menggunakan kamera perangkat (`mobile_scanner`) + tombol **Flash/Torch**. Barcode terdaftar langsung menambah stok ke **Manajemen Barang**; barcode baru langsung membuka form **Tambah Barang Baru** lengkap dengan harga HPP, harga jual, dan stok.
- **Pembayaran Cash/QRIS & Struk PDF**: Hitung kembalian otomatis & validasi uang kurang, QRIS Dinamis siap pindai, serta cetak/bagikan **Struk PDF**.
- **Inventaris & HPP/Laba**: Tambah/Edit Barang dengan kalkulasi **Estimasi Laba (+Rp & margin %)** khusus Pemilik, Pratinjau Kartu Kasir, Tambah Stok + Riwayat Stok Masuk, dan Kategori Barang.
- **Dashboard & Laporan PDF (Khusus Pemilik)**: 4 KPI utama, **Grafik Penjualan 7 Hari**, **Donut Chart Metode Pembayaran (Cash vs QRIS)**, Transaksi Terbaru, Stok Kritis, serta 4 Tab Laporan lengkap dengan **Export PDF**.
- **Tema & Pengaturan**: 6 tema warna siap pakai, kustomisasi warna sendiri, Mode Terang & Mode Gelap, Manajemen Pegawai (Detail Akun & Hapus jika ditolak), dan Info Warung.

## Struktur Proyek (`lib/`)
```text
lib/
├── main.dart
├── core/
│   ├── theme/          # Palet warna, 6 tema preset, ThemeData Light & Dark
│   ├── utils/          # Formatter Rupiah/tanggal & generator Export PDF
│   └── widgets/        # Brand mark, badge status, UserAvatar, StoreScope
├── data/
│   ├── models/         # Product, CartItem, TransactionRecord, Employee, StoreInfo
│   └── state/          # WarungStore (state management + persistensi SharedPreferences)
└── screens/
    ├── auth/           # Splash, Login, Register, Lupa Password, Status Akun
    ├── shell/          # MainShell responsif (Sidebar Desktop & BottomNav Mobile)
    ├── pos/            # Kasir, Input Manual Keranjang, Scan Kamera, QRIS, Struk
    ├── inventory/      # Manajemen Barang, Form HPP/Laba, Tambah Stok, Kategori
    ├── reports/        # Dashboard Pemilik/Kasir, Riwayat, 4 Tab Laporan + PDF
    └── settings/       # Tema & Warna, Pegawai, Info Warung, Profil + Foto/Password
```

## Menjalankan & Build
```bash
flutter pub get
flutter test
flutter run -d web-server     # Jalankan di Web (buka localhost di browser)
flutter build web --release   # Hasil deploy Web -> build/web/
flutter build apk --release   # Hasil APK Android -> build/app/outputs/flutter-apk/app-release.apk
```
