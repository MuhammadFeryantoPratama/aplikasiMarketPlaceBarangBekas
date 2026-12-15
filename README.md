# Revora — Aplikasi Marketplace Barang Bekas Berbasis Google ML Kit & REST API

**Revora** adalah aplikasi marketplace barang bekas berbasis **Flutter (GetX + arsitektur MVC)**, pemrosesan on-device **Google ML Kit**, dan layanan backend **REST API CodeIgniter 4** dengan database **MySQL**.

## Fitur Utama
- **Autentikasi & Profil:** Registrasi, login dengan token HMAC Bearer, dan edit profil/kota pengguna.
- **Beranda, Jelajah & Keranjang:** Pencarian barang, filter kategori & kondisi, pengurutan harga/terbaru, wishlist, dan checkout COD.
- **Smart Listing Google ML Kit (`Jual Barang`):**
  - **ML-01 Image Labeling:** Memfilter label `confidence >= 0.50`, menghitung skor berbobot berdasarkan `ml_label_mappings`, menyarankan kategori (`>= 0.70` otomatis utama), maksimal 5 tag, serta mengirim umpan balik `accepted`/`corrected_category_id` ke backend.
  - **ML-02 OCR Text Recognition:** Mengekstrak merek, model, spesifikasi produk, dan mendeteksi nomor telepon/tautan di foto (`contact_in_image` moderation check).
  - **ML-03 Barcode Scanning & Katalog:** Memindai barcode kemasan lewat kamera/input manual, memeriksa katalog `product_catalog` + peringatan duplikat listing aktif, serta menambah produk baru ke katalog (`POST /api/catalog`).
  - **ML-04 Object Detection:** Memvalidasi jumlah objek pada foto (`1–3` objek optimal) sebelum diterbitkan.
  - **Price Suggestion:** Statistik kuartil (`p25`, `median`, `p75`) dari `GET /api/price-suggestions`.
- **Chat Negosiasi, QR Handover COD, Ulasan & Moderasi:** Chat real-time per produk, verifikasi serah terima COD dengan pindai QR/token, ulasan rating penjual (`1-5`), serta laporan pelanggaran listing.

## Struktur Proyek
```
├── lib/
│   ├── app/
│   │   ├── bindings/        # GetX dependency bindings
│   │   ├── controllers/     # GetX MVC controllers
│   │   ├── models/          # Entity models & API DTOs
│   │   ├── routes/          # AppRoutes & AppPages
│   │   ├── services/        # RevoraApiClient, MlKitProcessorService, MlResultProcessor
│   │   ├── views/           # Halaman UI (Auth, Home, Explore, Sell, Detail, Cart, Chat, Orders, QR, Profile)
│   │   └── widgets/         # Komponen UI reusable (ProductCard, ProductImage, dll.)
│   └── core/                # Theme, constants, formatters
├── backend/                 # CodeIgniter 4 REST API + MySQL Migrations & Seeders
│   └── database/revora_db.sql
├── docs/                    # PRD, Dokumentasi API, Koleksi Postman, Laporan Pengujian
└── test/                    # Unit & Widget Tests Flutter
```

## Cara Menjalankan Backend (XAMPP + CodeIgniter 4)
1. Nyalakan **Apache** dan **MySQL** di XAMPP Control Panel.
2. Buat database `revora_db` lalu impor `backend/database/revora_db.sql` melalui phpMyAdmin (atau jalankan `php backend\spark migrate` dan `php backend\spark db:seed RevoraSeeder`).
3. Jalankan server REST API:
   ```bash
   C:\xampp\php\php.exe backend\spark serve --host 0.0.0.0 --port 8080
   ```

## Cara Menjalankan Aplikasi Flutter
- **Web (Chrome):**
  ```bash
  flutter run -d chrome
  ```
- **Android (Emulator / Perangkat Fisik):**
  ```bash
  flutter run
  ```
  *(Emulator Android otomatis terhubung ke `http://10.0.2.2:8080/api`. Untuk perangkat fisik, ubah lewat `--dart-define=REVORA_API_BASE_URL=http://<IP-LAPTOP>:8080/api`.)*

## Dokumentasi Proyek
- [PRD & Analisis Sistem](docs/PRD_Revora.md)
- [Dokumentasi Endpoint REST API](docs/API_DOCUMENTATION.md)
- [Koleksi Postman](docs/Revora_Postman_Collection.json)
- [Laporan Pengujian](docs/LAPORAN_PENGUJIAN.md)
