# Dokumentasi REST API — Revora (CodeIgniter 4)

- **Base URL (Local/Web):** `http://localhost:8080/api`
- **Base URL (Android Emulator):** `http://10.0.2.2:8080/api`
- **Autentikasi:** `Authorization: Bearer <token>` (didapat dari `/api/auth/register` atau `/api/auth/login`)

## Format Amplop JSON Standar
**Sukses:**
```json
{
  "success": true,
  "data": {},
  "meta": { "page": 1, "limit": 20, "total": 6 }
}
```
**Gagal:**
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Pesan kesalahan",
    "details": []
  }
}
```

---

## 1. Health & Autentikasi
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/health` | - | Mengecek status layanan backend CodeIgniter 4. |
| `POST` | `/api/auth/register` | - | Registrasi akun baru (`name`, `email`, `password`, opsional `city`). |
| `POST` | `/api/auth/login` | - | Login pengguna dan mengembalikan `token` + objek `user`. |
| `GET` | `/api/auth/me` | Ya | Mengambil profil pengguna yang sedang login. |
| `PATCH` | `/api/users/me` | Ya | Memperbarui `name`, `city`, atau `username` profil pengguna. |

---

## 2. Kategori, Produk (CRUD) & Saran Harga
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/categories` | - | Mengambil daftar seluruh kategori produk. |
| `GET` | `/api/products` | Opsional | Daftar produk aktif dengan query `q`, `category`, `condition`, `sort` (`newest`, `price_asc`, `price_desc`), `recommended`, `latest`, `mine=true`, `page`, `limit`. |
| `GET` | `/api/products/{id}` | - | Detail lengkap satu produk termasuk rating penjual & `flags`. |
| `POST` | `/api/products` | Ya | Membuat listing baru (`title`, `price`, `category_id`/`category_slug`, `condition`, `location`, `brand`, `model`, `barcode`, `description`, `tags`, `flags`). |
| `PATCH` | `/api/products/{id}` | Ya | Mengubah data listing milik sendiri. |
| `PATCH` | `/api/products/{id}/status` | Ya | Mengubah status listing (`active`, `sold`, `deleted`). |
| `POST` | `/api/products/{id}/images` | Ya | Mengunggah foto listing via `multipart/form-data` (field `image`, maksimal 5 MB, format `jpg/jpeg/png/webp`). |
| `DELETE` | `/api/products/{id}` | Ya | Soft-delete listing (`status = deleted`). |
| `GET` | `/api/price-suggestions` | - | Menghitung statistik harga pasar (`min_price`, `p25_price`, `median_price`, `p75_price`, `max_price`, `sample_count`) berdasarkan `category_slug`/`category_id`, `brand`, `condition`. |

---

## 3. Google ML Kit, Katalog Barcode & Riwayat Scan
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/ml/label-mappings` | - | Mengambil aturan pemetaan label Google ML Kit ke kategori (`weight`, `min_confidence`). |
| `GET` | `/api/ml/scan-results` | Ya | Mengambil riwayat hasil scan ML Kit milik pengguna login. |
| `POST` | `/api/ml/scan-results` | Ya | Menyimpan hasil scan (`feature_type`, `summary`, `confidence`, `tags`, `raw_result`, `processed_result`, `accepted`, `corrected_category_id`, `product_id`). |
| `PATCH` | `/api/ml/scan-results/{id}` | Ya | Mengirim umpan balik pengguna atas akurasi prediksi ML (`accepted`, `corrected_category_id`, `product_id`). |
| `DELETE` | `/api/ml/scan-results/{id}` | Ya | Menghapus satu entri riwayat scan milik pengguna. |
| `GET` | `/api/catalog/barcode/{kode}` | - | Mencari produk pada `product_catalog` / `products` berdasarkan kode barcode serta mengembalikan `duplicate_active_count` dan `duplicate_warning`. |
| `POST` | `/api/catalog` | Ya | Menambahkan entri produk baru ke katalog barcode (`barcode`, `brand`, `name`, `category_slug`/`category_id`, `specs`). |

---

## 4. Wishlist, Keranjang & Chat Negosiasi
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/wishlist` | Ya | Daftar produk favorit pengguna. |
| `POST` | `/api/wishlist/toggle` | Ya | Tambah/hapus produk pada wishlist (`product_id`). |
| `GET` | `/api/cart` | Ya | Daftar barang dalam keranjang pengguna. |
| `POST` | `/api/cart` | Ya | Menambahkan produk ke keranjang (`product_id`). |
| `DELETE` | `/api/cart/{productId}` | Ya | Menghapus satu produk dari keranjang. |
| `DELETE` | `/api/cart` | Ya | Mengosongkan keranjang pengguna. |
| `GET` | `/api/conversations` | Ya | Daftar percakapan pembeli–penjual. |
| `POST` | `/api/conversations` | Ya | Membuka atau mengambil percakapan untuk `product_id`. |
| `GET` | `/api/conversations/{id}/messages` | Ya | Daftar pesan dalam satu percakapan. |
| `POST` | `/api/conversations/{id}/messages` | Ya | Mengirim pesan teks/penawaran harga (`content`). |

---

## 5. Pesanan COD, QR Handover, Ulasan & Moderasi
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/orders` | Ya | Daftar pesanan COD sebagai pembeli atau penjual. |
| `POST` | `/api/orders` | Ya | Membuat pesanan COD (`product_ids[]`) beserta token QR sekali pakai. |
| `POST` | `/api/orders/{id}/confirm-handover` | Ya | Memverifikasi `token` QR serah terima COD dan mengubah status ke `completed`. |
| `POST` | `/api/orders/{id}/review` | Ya | Memberikan rating (`1-5`) dan `comment` setelah pesanan selesai, sekaligus memperbarui rata-rata rating penjual. |
| `GET` | `/api/users/{id}/reviews` | - | Melihat seluruh ulasan dan statistik rating pengguna. |
| `GET` | `/api/reports` | Ya | Daftar laporan moderasi yang pernah dibuat pengguna. |
| `POST` | `/api/reports` | Ya | Melaporkan listing atau penjual (`product_id`, `reported_user_id`, `reason`, `description`). |
