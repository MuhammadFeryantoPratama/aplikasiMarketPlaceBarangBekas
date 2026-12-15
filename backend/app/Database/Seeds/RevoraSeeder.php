<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

class RevoraSeeder extends Seeder
{
    public function run(): void
    {
        $now = date('Y-m-d H:i:s');
        $defaultPasswordHash = password_hash('password123', PASSWORD_BCRYPT);

        $users = [
            [
                'name'          => 'Feryanto Pratama',
                'username'      => 'feryanto',
                'email'         => 'feryanto@revora.id',
                'password_hash' => $defaultPasswordHash,
                'city'          => 'Banjarmasin',
                'rating'        => 4.90,
                'review_count'  => 12,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'name'          => 'Ucup Pratama',
                'username'      => 'ucup',
                'email'         => 'ucup@revora.id',
                'password_hash' => $defaultPasswordHash,
                'city'          => 'Banjarmasin',
                'rating'        => 4.90,
                'review_count'  => 18,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'name'          => 'Rina Sari',
                'username'      => 'rinasari',
                'email'         => 'rina@revora.id',
                'password_hash' => $defaultPasswordHash,
                'city'          => 'Banjarbaru',
                'rating'        => 4.80,
                'review_count'  => 9,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'name'          => 'Dimas Putra',
                'username'      => 'dimasputra',
                'email'         => 'dimas@revora.id',
                'password_hash' => $defaultPasswordHash,
                'city'          => 'Banjarbaru',
                'rating'        => 4.70,
                'review_count'  => 6,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
            [
                'name'          => 'Nadia Putri',
                'username'      => 'nadiaputri',
                'email'         => 'nadia@revora.id',
                'password_hash' => $defaultPasswordHash,
                'city'          => 'Banjarmasin',
                'rating'        => 4.80,
                'review_count'  => 11,
                'created_at'    => $now,
                'updated_at'    => $now,
            ],
        ];

        $userMap = [];
        foreach ($users as $user) {
            $existing = $this->db->table('users')->where('email', $user['email'])->get()->getRowArray();
            if ($existing !== null) {
                $userMap[$user['username']] = (int) $existing['id'];
                continue;
            }
            $this->db->table('users')->insert($user);
            $userMap[$user['username']] = (int) $this->db->insertID();
        }

        $categories = [
            ['name' => 'Elektronik', 'slug' => 'elektronik', 'icon' => 'devices', 'created_at' => $now, 'updated_at' => $now],
            ['name' => 'Hobi & Olahraga', 'slug' => 'hobi', 'icon' => 'directions_bike', 'created_at' => $now, 'updated_at' => $now],
            ['name' => 'Furnitur', 'slug' => 'furnitur', 'icon' => 'chair', 'created_at' => $now, 'updated_at' => $now],
            ['name' => 'Fashion', 'slug' => 'fashion', 'icon' => 'checkroom', 'created_at' => $now, 'updated_at' => $now],
        ];

        $categoryMap = [];
        foreach ($categories as $category) {
            $existing = $this->db->table('categories')->where('slug', $category['slug'])->get()->getRowArray();
            if ($existing !== null) {
                $categoryMap[$category['slug']] = (int) $existing['id'];
                continue;
            }
            $this->db->table('categories')->insert($category);
            $categoryMap[$category['slug']] = (int) $this->db->insertID();
        }

        if ($this->db->table('products')->countAllResults() === 0) {
            $products = [
                [
                    'user_id'        => $userMap['ucup'],
                    'category_id'    => $categoryMap['elektronik'],
                    'title'          => 'Sony WH-1000XM4 Wireless',
                    'description'    => 'Headphone wireless noise cancelling kondisi sangat mulus lengkap dengan hard case dan kabel original.',
                    'price'          => 2150000,
                    'condition'      => 'Like New',
                    'location'       => 'Banjarmasin',
                    'brand'          => 'Sony',
                    'model'          => 'WH-1000XM4',
                    'barcode'        => '4548736112162',
                    'image_url'      => 'assets/images/headphones.jpg',
                    'tags'           => json_encode(['#headphone', '#sony', '#wireless', '#anc']),
                    'is_recommended' => 1,
                    'is_latest'      => 0,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
                [
                    'user_id'        => $userMap['rinasari'],
                    'category_id'    => $categoryMap['elektronik'],
                    'title'          => 'Kamera Mirrorless Kit 15-45mm',
                    'description'    => 'Kamera mirrorless ringan siap pakai, lensa bersih bebas jamur, bonus tas kamera.',
                    'price'          => 4400000,
                    'condition'      => 'Very Good',
                    'location'       => 'Banjarbaru',
                    'brand'          => 'Canon',
                    'model'          => 'EOS M50 Kit 15-45mm',
                    'barcode'        => '4549292109123',
                    'image_url'      => 'assets/images/camera.jpg',
                    'tags'           => json_encode(['#kamera', '#mirrorless', '#canon']),
                    'is_recommended' => 1,
                    'is_latest'      => 0,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
                [
                    'user_id'        => $userMap['ucup'],
                    'category_id'    => $categoryMap['elektronik'],
                    'title'          => 'Keyboard Mekanikal Wireless',
                    'description'    => 'Keyboard 75% dual mode Bluetooth dan USB-C, switch tactile empuk.',
                    'price'          => 680000,
                    'condition'      => 'Like New',
                    'location'       => 'Banjarmasin',
                    'brand'          => 'Keychron',
                    'model'          => 'K2 V2 Wireless',
                    'barcode'        => '6972546100123',
                    'image_url'      => 'assets/images/keyboard.jpg',
                    'tags'           => json_encode(['#keyboard', '#mechanical', '#wireless']),
                    'is_recommended' => 1,
                    'is_latest'      => 1,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
                [
                    'user_id'        => $userMap['dimasputra'],
                    'category_id'    => $categoryMap['hobi'],
                    'title'          => 'Sepeda Lipat Polygon Urbano',
                    'description'    => 'Sepeda lipat ringan rangka alloy, rem cakram pakem, siap gowes.',
                    'price'          => 1850000,
                    'condition'      => 'Very Good',
                    'location'       => 'Banjarbaru',
                    'brand'          => 'Polygon',
                    'model'          => 'Urbano 3',
                    'barcode'        => null,
                    'image_url'      => 'assets/images/folding_bike.jpg',
                    'tags'           => json_encode(['#sepeda', '#polygon', '#sepedalipat']),
                    'is_recommended' => 0,
                    'is_latest'      => 1,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
                [
                    'user_id'        => $userMap['nadiaputri'],
                    'category_id'    => $categoryMap['furnitur'],
                    'title'          => 'Kursi Kerja Ergonomis Mesh',
                    'description'    => 'Kursi kerja sandaran jaring adem, hidrolik dan roda normal.',
                    'price'          => 750000,
                    'condition'      => 'Good',
                    'location'       => 'Banjarmasin',
                    'brand'          => 'Ergotec',
                    'model'          => 'Mesh Pro 820',
                    'barcode'        => null,
                    'image_url'      => 'assets/images/office_chair.jpg',
                    'tags'           => json_encode(['#kursikerja', '#ergonomis', '#furnitur']),
                    'is_recommended' => 0,
                    'is_latest'      => 1,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
                [
                    'user_id'        => $userMap['rinasari'],
                    'category_id'    => $categoryMap['fashion'],
                    'title'          => 'Jaket Denim Classic Fit L',
                    'description'    => 'Jaket denim biru klasik ukuran L, bahan tebal nyaman.',
                    'price'          => 185000,
                    'condition'      => 'Like New',
                    'location'       => 'Martapura',
                    'brand'          => 'Levis',
                    'model'          => 'Trucker Classic L',
                    'barcode'        => null,
                    'image_url'      => 'assets/images/denim_jacket.jpg',
                    'tags'           => json_encode(['#jaket', '#denim', '#fashion']),
                    'is_recommended' => 0,
                    'is_latest'      => 1,
                    'status'         => 'active',
                    'created_at'     => $now,
                    'updated_at'     => $now,
                ],
            ];

            $this->db->table('products')->insertBatch($products);
        }

        $firstProduct = $this->db->table('products')->orderBy('id', 'ASC')->get()->getRowArray();
        if ($firstProduct !== null) {
            $buyerId   = $userMap['feryanto'];
            $sellerId  = (int) $firstProduct['user_id'];
            $productId = (int) $firstProduct['id'];

            if ($this->db->table('cart_items')->countAllResults() === 0) {
                $this->db->table('cart_items')->insert([
                    'user_id'     => $buyerId,
                    'product_id'  => $productId,
                    'is_selected' => 1,
                    'created_at'  => $now,
                    'updated_at'  => $now,
                ]);
            }

            if ($this->db->table('conversations')->countAllResults() === 0) {
                $this->db->table('conversations')->insert([
                    'product_id' => $productId,
                    'buyer_id'   => $buyerId,
                    'seller_id'  => $sellerId,
                    'created_at' => $now,
                    'updated_at' => $now,
                ]);
                $convId = (int) $this->db->insertID();
                $this->db->table('messages')->insertBatch([
                    [
                        'conversation_id' => $convId,
                        'sender_id'       => $buyerId,
                        'content'         => 'Halo kak, headphone Sony WH-1000XM4 nya masih ada?',
                        'created_at'      => $now,
                    ],
                    [
                        'conversation_id' => $convId,
                        'sender_id'       => $sellerId,
                        'content'         => 'Masih ready kak! Bisa COD area Banjarmasin dan verifikasi QR di aplikasi.',
                        'created_at'      => $now,
                    ],
                ]);
            }

            if ($this->db->table('orders')->countAllResults() === 0) {
                $this->db->table('orders')->insert([
                    'buyer_id'        => $buyerId,
                    'seller_id'       => $sellerId,
                    'product_id'      => $productId,
                    'price'           => (int) $firstProduct['price'],
                    'delivery_method' => 'COD (Ketemu Langsung)',
                    'status'          => 'pending_handover',
                    'handover_token'  => 'REV-COD-8492',
                    'created_at'      => $now,
                    'updated_at'      => $now,
                ]);
            }

            if ($this->db->table('ml_scan_results')->countAllResults() === 0) {
                $this->db->table('ml_scan_results')->insertBatch([
                    [
                        'user_id'      => $buyerId,
                        'feature_type' => 'IMAGE_LABEL',
                        'summary'      => 'Sony WH-1000XM4 · Elektronik (92%)',
                        'confidence'   => 0.92,
                        'tags'         => json_encode(['#elektronik', '#headphone', '#wireless']),
                        'created_at'   => $now,
                    ],
                    [
                        'user_id'      => $buyerId,
                        'feature_type' => 'BARCODE',
                        'summary'      => 'Barcode 4548736112162 · Sony WH-1000XM4 Wireless',
                        'confidence'   => 1.00,
                        'tags'         => json_encode(['#sony', '#headphone']),
                        'created_at'   => $now,
                    ],
                ]);
            }
        }

        if ($this->db->table('ml_label_mappings')->countAllResults() === 0) {
            $mappings = [
                ['label' => 'headphones', 'category_id' => $categoryMap['elektronik'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'audio equipment', 'category_id' => $categoryMap['elektronik'], 'weight' => 0.90, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'camera', 'category_id' => $categoryMap['elektronik'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'lens', 'category_id' => $categoryMap['elektronik'], 'weight' => 0.85, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'keyboard', 'category_id' => $categoryMap['elektronik'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'laptop', 'category_id' => $categoryMap['elektronik'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'mobile phone', 'category_id' => $categoryMap['elektronik'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'gadget', 'category_id' => $categoryMap['elektronik'], 'weight' => 0.80, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'electronics', 'category_id' => $categoryMap['elektronik'], 'weight' => 0.90, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'bicycle', 'category_id' => $categoryMap['hobi'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'sports equipment', 'category_id' => $categoryMap['hobi'], 'weight' => 0.90, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'musical instrument', 'category_id' => $categoryMap['hobi'], 'weight' => 0.95, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'chair', 'category_id' => $categoryMap['furnitur'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'furniture', 'category_id' => $categoryMap['furnitur'], 'weight' => 0.95, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'table', 'category_id' => $categoryMap['furnitur'], 'weight' => 0.95, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'desk', 'category_id' => $categoryMap['furnitur'], 'weight' => 0.90, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'jacket', 'category_id' => $categoryMap['fashion'], 'weight' => 1.00, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'denim', 'category_id' => $categoryMap['fashion'], 'weight' => 0.95, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'clothing', 'category_id' => $categoryMap['fashion'], 'weight' => 0.90, 'min_confidence' => 0.50, 'created_at' => $now],
                ['label' => 'shoe', 'category_id' => $categoryMap['fashion'], 'weight' => 0.95, 'min_confidence' => 0.50, 'created_at' => $now],
            ];
            $this->db->table('ml_label_mappings')->insertBatch($mappings);
        }

        if ($this->db->table('product_catalog')->countAllResults() === 0) {
            $catalogItems = [
                [
                    'barcode'     => '4548736112162',
                    'brand'       => 'Sony',
                    'name'        => 'Sony WH-1000XM4 Wireless ANC Headphones',
                    'category_id' => $categoryMap['elektronik'],
                    'specs'       => 'Active Noise Cancelling, Bluetooth 5.0, baterai hingga 30 jam, USB-C.',
                    'created_by'  => $userMap['ucup'],
                    'created_at'  => $now,
                    'updated_at'  => $now,
                ],
                [
                    'barcode'     => '4549292109123',
                    'brand'       => 'Fujifilm / Canon',
                    'name'        => 'Kamera Mirrorless Kit 15-45mm',
                    'category_id' => $categoryMap['elektronik'],
                    'specs'       => 'Sensor APS-C 24MP, Lensa Kit 15-45mm IS STM, Full HD / 4K.',
                    'created_by'  => $userMap['rinasari'],
                    'created_at'  => $now,
                    'updated_at'  => $now,
                ],
                [
                    'barcode'     => '6972546100123',
                    'brand'       => 'Keychron',
                    'name'        => 'Keychron K2 Mechanical Keyboard Wireless',
                    'category_id' => $categoryMap['elektronik'],
                    'specs'       => 'Layout 75%, Bluetooth / USB-C, Gateron Brown Hot-Swappable.',
                    'created_by'  => $userMap['nadiaputri'],
                    'created_at'  => $now,
                    'updated_at'  => $now,
                ],
            ];
            $this->db->table('product_catalog')->insertBatch($catalogItems);
        }
    }
}
