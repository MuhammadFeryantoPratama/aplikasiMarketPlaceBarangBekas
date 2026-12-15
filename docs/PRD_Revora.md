# PRD & Dokumen Analisis Kebutuhan Sistem — Revora Marketplace Barang Bekas

## 1. Ringkasan Proyek
**Revora** adalah aplikasi marketplace barang bekas berbasis mobile (Android & Web) dengan **Flutter (GetX + arsitektur MVC)**, pemrosesan kecerdasan buatan pada perangkat menggunakan **Google ML Kit**, dan layanan backend **RESTful API CodeIgniter 4** dengan database **MySQL (`revora_db`)**.

Proyek ini memenuhi ketentuan **Integrated Project Pengembangan Aplikasi Android Berbasis Google ML Kit dan REST API** (CPL05, CPL08, CPMK051, CPMK082, CPMK084), di mana keluaran mentah Google ML Kit tidak hanya ditampilkan tetapi **diolah menjadi keputusan bisnis** sebelum dikirim dan disimpan ke backend REST API.

---

## 2. Permasalahan & Solusi
1. **Proses pasang iklan barang bekas lambat dan rawan salah kategori** -> Diselesaikan lewat **Smart Listing (ML-01)** dengan Image Labeling, pemetaan bobot label ke kategori (`ml_label_mappings`), dan ambang kepercayaan (`>= 0.70` kategori utama, `0.50–0.70` perlu konfirmasi).
2. **Penjual kesulitan mengisi merek/spesifikasi serta berisiko melanggar moderasi (nomor HP di foto)** -> Diselesaikan lewat **ML-02 OCR Text Recognition** untuk ekstraksi merek/model/spesifikasi dan deteksi info kontak (`contact_in_image`).
3. **Risiko listing duplikat & pengisian katalog produk bermerek memakan waktu** -> Diselesaikan lewat **ML-03 Barcode Scanning** yang mengecek `GET /api/catalog/barcode/{kode}` serta memperingatkan adanya listing aktif serupa, sekaligus fitur kontribusi katalog `POST /api/catalog`.
4. **Kualitas foto produk kurang jelas (terlalu ramai/tidak ada objek)** -> Diselesaikan lewat **ML-04 Object Detection** yang memvalidasi jumlah objek utama (`1–3` objek valid).
5. **Penjual ragu menentukan harga wajar & verifikasi serah terima COD** -> Diselesaikan lewat **Price Suggestion API** (`median`, `p25`, `p75`), **QR Handover Verification**, **Ulasan Penjual (`reviews`)**, dan **Moderasi (`reports`)**.

---

## 3. Arsitektur Sistem
Alur end-to-end sistem:
```
Pengguna -> Aplikasi Android (Flutter GetX MVC) -> Google ML Kit (On-Device)
         -> MlResultProcessor (Pengolahan Hasil) -> REST API CodeIgniter 4 -> MySQL (revora_db)
```

### Lapisan Aplikasi
- **Presentation & State (Flutter GetX MVC):**
  - `lib/app/models/`: `Product`, `ProductDto`, `CategoryItem`, `CartItem`, `CodOrder`, `ChatConversation`, `MlSuggestion`, `MlScanRecord`, `BarcodeCatalogEntry`, `PriceSuggestionData`.
  - `lib/app/controllers/`: `AuthController`, `HomeController`, `CartController`, `ChatController`, `OrdersController`, `MlScanController`, `MainShellController`.
  - `lib/app/services/`: `RevoraApiClient`, `MlKitProcessorService`, `MlResultProcessor`, `ApiConfig`.
  - `lib/app/views/`: `AuthPage`, `MainShellPage`, `HomePage`, `ExplorePage`, `SellPage`, `ProductDetailPage`, `CartPage`, `ChatListPage`, `ChatDetailPage`, `OrdersPage`, `HandoverQrPage`, `MyListingsPage`, `ScanHistoryPage`, `ProfilePage`.
- **On-Device AI (Google ML Kit):**
  - `google_mlkit_image_labeling` (`^1.0.3`)
  - `google_mlkit_text_recognition` (`^1.0.3`)
  - `google_mlkit_barcode_scanning` (`^1.0.3`)
  - `google_mlkit_object_detection` (`^1.0.3`)
  - `image_picker` (`^1.2.4`) dengan fallback bersih saat dijalankan di Chrome/Desktop/pengujian unit.
- **Backend REST API (`backend/`):**
  - CodeIgniter 4.7.x dengan autentikasi HMAC Bearer token (`TokenService`), filter CORS, dan format amplop JSON konsisten (`success`, `data`, `meta`, `error`).
  - Rancangan backend agnostik klien (dapat diakses oleh Android, Web, maupun Postman/klien lain).

---

## 4. Fitur Utama & Pengolahan Hasil ML Kit

| Kode | Fitur | Teknologi ML Kit | Pengolahan Hasil (`MlResultProcessor` & Backend) |
| :--- | :--- | :--- | :--- |
| **ML-01** | Smart Category & Tagging | `ImageLabeler` | Filter `confidence >= 0.50`, hitung skor berbobot terhadap aturan `ml_label_mappings`, tentukan kategori utama (`>= 0.70`), hasilkan maksimal 5 hashtag, lalu kirim umpan balik `accepted` / `corrected_category_id` ke `PATCH /api/ml/scan-results/{id}`. |
| **ML-02** | Ekstraksi Merek, Spesifikasi & Moderasi | `TextRecognizer` | Normalisasi teks, ekstrak merek/model/spesifikasi dengan regex, dan deteksi nomor telepon/URL/handle (`hasContactInfo` -> flag `contact_in_image`). |
| **ML-03** | Katalog Barcode & Serah Terima COD | `BarcodeScanner` | Pindai barcode kemasan -> lookup `GET /api/catalog/barcode/{kode}` + deteksi duplikat listing aktif + tambah ke katalog (`POST /api/catalog`); pindai QR token serah terima COD pada `HandoverQrPage`. |
| **ML-04** | Validasi Objek Foto Listing | `ObjectDetector` | Menghitung objek pada foto (`1-3` objek valid; `0` atau `>3` memicu peringatan fokus foto sebelum publish). |

---

## 5. Desain Database MySQL (`revora_db`)
Total **13 tabel** aplikasi dikelola lewat migrasi CodeIgniter 4 (`backend/app/Database/Migrations/`) dan tersedia dalam dump SQL siap impor ([backend/database/revora_db.sql](../backend/database/revora_db.sql)):

1. `users` — akun penjual/pembeli, kota, `rating`, `review_count`.
2. `categories` — kategori barang bekas (`elektronik`, `hobi`, `furnitur`, `fashion`).
3. `products` — daftar barang (`price`, `condition`, `location`, `brand`, `model`, `barcode`, `image_url`, `tags`, `flags`, `status`).
4. `wishlists` — barang favorit per pengguna.
5. `cart_items` — item keranjang belanja per pengguna.
6. `conversations` — percakapan negosiasi pembeli–penjual per produk.
7. `messages` — isi pesan obrolan.
8. `orders` — pesanan COD beserta `handover_token` dan `handover_confirmed_at`.
9. `ml_scan_results` — riwayat hasil pemindaian ML Kit (`raw_result`, `processed_result`, `accepted`, `corrected_category_id`, `product_id`).
10. `ml_label_mappings` — tabel aturan bobot label ML Kit ke kategori Revora.
11. `product_catalog` — katalog produk berbasis barcode yang dapat dicari dan ditambah pengguna.
12. `reports` — laporan moderasi pengguna atas listing atau penjual.
13. `reviews` — ulasan dan rating bintang (1–5) pembeli setelah COD selesai.

---

## 6. Fungsionalitas CRUD Lengkap
- **Create:** Register/Login, Tambah Barang + Upload Foto Multipart, Tambah Keranjang, Buat Percakapan & Pesan, Checkout Pesanan COD, Simpan Hasil Scan ML Kit, Tambah Katalog Barcode, Kirim Laporan, Kirim Ulasan.
- **Read:** Feed Beranda, Pencarian/Filter/Sortir Produk, Saran Harga Pasar, Label Mapping ML Kit, Lookup Barcode, Riwayat Scan, Keranjang, Daftar Chat, Daftar Pesanan, Ulasan Penjual.
- **Update:** Edit Profil, Edit Detail Barang, Ubah Status Barang (`active`/`sold`/`deleted`), Verifikasi QR Serah Terima COD (`completed`), Feedback Akurasi Scan ML Kit (`accepted`/`corrected_category_id`).
- **Delete:** Hapus/Soft-delete Listing, Hapus Item Keranjang/Kosongkan Keranjang, Hapus Riwayat Scan ML Kit, Toggle Hapus Wishlist.
