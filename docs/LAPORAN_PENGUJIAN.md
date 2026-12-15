# Laporan Pengujian Aplikasi Revora (Google ML Kit + REST API CodeIgniter 4)

## 1. Lingkungan Pengujian
- **Frontend:** Flutter SDK `^3.13.2` (GetX + MVC), `image_picker: ^1.2.4`, `google_mlkit_image_labeling: ^1.0.3`, `google_mlkit_text_recognition: ^1.0.3`, `google_mlkit_barcode_scanning: ^1.0.3`, `google_mlkit_object_detection: ^1.0.3`.
- **Backend:** CodeIgniter `v4.7.7`, PHP `8.2.12`, MySQL/MariaDB XAMPP (`revora_db` di `127.0.0.1:3306`).
- **Build Target:** Android Debug APK (`minSdk >= 21`, `com.revora.app.revora`).

---

## 2. Ringkasan Hasil Pengujian Terotomasi

| Jenis Pengujian | Perintah Eksekusi | Hasil Observasi |
| :--- | :--- | :--- |
| **Static Analysis Flutter** | `flutter analyze --no-pub` | **Lulus** — `No issues found!` |
| **Flutter Unit & Widget Tests** | `flutter test --no-pub` | **Lulus** — `18` skenario lulus seluruhnya (`All tests passed!`) |
| **Backend CI4 Feature Tests** | `.\vendor\bin\phpunit.bat --no-coverage tests\feature\ApiEndpointsTest.php` | **Lulus** — `OK (7 tests, 36 assertions)` terhubung ke MySQL `revora_db` |
| **Build Android APK (Debug)** | `flutter build apk --debug --no-pub` | **Lulus** — `Built build\app\outputs\flutter-apk\app-debug.apk` (`168.6s`) |

---

## 3. Rincian Skenario Pengujian

### A. Pengolahan Hasil Google ML Kit (`test/ml_processor_test.dart`)
| ID | Fitur | Skenario & Verifikasi | Status |
| :--- | :--- | :--- | :---: |
| **ML-01A** | Image Labeling | Label kepercayaan tinggi (`Headphones 0.93`, `Audio equipment 0.85`, `Electronics 0.80`) terpetakan berbobot ke `elektronik` dengan `isPrimaryAccepted = true`, maksimal 5 hashtag, dan label `< 0.50` (`Noise 0.25`) disaring. | **Lulus** |
| **ML-01B** | Image Labeling | Label rentang `0.50–0.70` (`Chair 0.60`) ditandai `isPossibleMatch = true` dan `isPrimaryAccepted = false` untuk konfirmasi pengguna. | **Lulus** |
| **ML-02A** | OCR + Moderasi | Teks `"Sony WH-1000XM4 Wireless ANC USB-C Hubungi WA 0812-3456-7890 @tokobekas"` berhasil mengekstrak merek `Sony`, model `WH-1000XM4`, spesifikasi (`Wireless`, `ANC`), dan mendeteksi pelanggaran kontak (`hasContactInfo = true`). | **Lulus** |
| **ML-02B** | OCR Bersih | Teks tanpa nomor telepon/akun menghasilkan `hasContactInfo = false`. | **Lulus** |
| **ML-04** | Object Detection | Validasi jumlah objek menandai `0` atau `>3` (`5`) objek sebagai `isValid = false`, sedangkan `1` objek utama sebagai `isValid = true`. | **Lulus** |

### B. Antarmuka & Alur Aplikasi Flutter (`test/widget_test.dart` & `test/api_client_test.dart`)
| Skenario | Cakupan Pengujian | Status |
| :--- | :--- | :---: |
| Auth Masuk & Daftar | Validasi form, toggle visibility sandi, registrasi ke `MainShellPage`, dan keluar akun. | **Lulus** |
| Beranda, Filter & Wishlist | Rendering Beranda, filter kategori `Hobi & Olahraga`, toggle wishlist, dan sinkronisasi profil + edit profil. | **Lulus** |
| Jelajah, Chat & Jual Barang | Pencarian pada Jelajah, kirim pesan Chat Penjual, Smart Listing `Terapkan Saran`, publikasi barang ke `Barang Saya`, ubah status `Tandai Terjual`. | **Lulus** |
| Laporan Listing & Review COD | Mengirim laporan pada `ProductDetailPage`, checkout keranjang, verifikasi QR serah terima COD, dan memberi rating 5 bintang di `HandoverQrPage`. | **Lulus** |
| Kontribusi Katalog Barcode | Scan barcode yang belum terdaftar memunculkan aksi `Tambah ke Katalog`, menyimpan entri baru, dan mengisi form `Jual Barang`. | **Lulus** |
| Integrasi HTTP `RevoraApiClient` | Parsing login token HMAC, error 401 (`ApiServerException`), serta sinkronisasi kategori & produk CI4. | **Lulus** |

### C. Pengujian Backend REST API CodeIgniter 4 (`backend/tests/feature/ApiEndpointsTest.php`)
| Test Case | Endpoint / Komponen yang Diuji | Status |
| :--- | :--- | :---: |
| `testHealthEndpointReturnsSuccessEnvelope` | `GET /api/health` mengembalikan status `200` dan amplop `{success: true}`. | **Lulus** |
| `testCorsPreflightReturnsNoContentWithHeaders` | `OPTIONS /api/products` mengembalikan `204` dengan header CORS. | **Lulus** |
| `testTokenServiceSignsAndVerifiesClaims` | `TokenService` membuat token HMAC dan menolak token yang dimodifikasi. | **Lulus** |
| `testMlLabelMappingsAndBarcodeLookupWork` | `GET /api/ml/label-mappings` dan `GET /api/catalog/barcode/4548736112162` (memverifikasi `brand = Sony` & `duplicate_warning = true`). | **Lulus** |
| `testPriceSuggestionsEndpointReturnsPercentiles` | `GET /api/price-suggestions?category_slug=elektronik` mengembalikan kuartil `p25_price`, `median_price`, dan `p75_price`. | **Lulus** |
| `testMlScanResultLifecycleAndFeedback` | `POST /api/ml/scan-results` (201) + `PATCH /api/ml/scan-results/{id}` menyimpan `raw_result`, `processed_result`, dan feedback koreksi kategori. | **Lulus** |
| `testCreateCatalogReportAndReviewEndpoints` | `POST /api/catalog`, `POST /api/reports`, `POST /api/orders/{id}/review`, dan `GET /api/users/{id}/reviews`. | **Lulus** |

---

## 4. Catatan Pengujian Perangkat Nyata
Pengujian pemindaian kamera Google ML Kit (`ImageLabeler`, `TextRecognizer`, `BarcodeScanner`, `ObjectDetector`) di atas telah dikompilasi ke dalam APK (`app-debug.apk`) dan diuji logika pengolahannya melalui unit test; pengujian tangkapan kamera langsung dilakukan pada perangkat Android fisik / emulator Android dengan kamera aktif saat demonstrasi aplikasi.
