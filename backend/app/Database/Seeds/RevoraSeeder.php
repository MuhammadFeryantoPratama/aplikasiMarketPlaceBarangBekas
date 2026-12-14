<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

class RevoraSeeder extends Seeder
{
    public function run(): void
    {
        $now = date('Y-m-d H:i:s');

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

        if ($this->db->table('products')->countAllResults() > 0) {
            return;
        }

        $products = [
            [
                'category_id'    => $categoryMap['elektronik'],
                'title'          => 'Sony WH-1000XM4 Wireless',
                'description'    => 'Headphone noise cancelling kondisi mulus lengkap dengan case.',
                'price'          => 2150000,
                'condition'      => 'Like New',
                'location'       => 'Banjarmasin',
                'brand'          => 'Sony',
                'model'          => 'WH-1000XM4',
                'image_url'      => 'assets/images/headphones.jpg',
                'is_recommended' => 1,
                'is_latest'      => 0,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
            [
                'category_id'    => $categoryMap['elektronik'],
                'title'          => 'Kamera Mirrorless Kit 15-45mm',
                'description'    => 'Kamera mirrorless ringan siap pakai, lensa bersih tanpa jamur.',
                'price'          => 4400000,
                'condition'      => 'Very Good',
                'location'       => 'Banjarbaru',
                'brand'          => 'Canon',
                'model'          => 'EOS M50',
                'image_url'      => 'assets/images/camera.jpg',
                'is_recommended' => 1,
                'is_latest'      => 0,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
            [
                'category_id'    => $categoryMap['elektronik'],
                'title'          => 'Keyboard Mekanikal Wireless',
                'description'    => 'Keyboard 75% dual mode Bluetooth/USB-C switch tactile.',
                'price'          => 680000,
                'condition'      => 'Like New',
                'location'       => 'Banjarmasin',
                'brand'          => 'Keychron',
                'model'          => 'K2 Wireless',
                'image_url'      => 'assets/images/keyboard.jpg',
                'is_recommended' => 1,
                'is_latest'      => 1,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
            [
                'category_id'    => $categoryMap['hobi'],
                'title'          => 'Sepeda Lipat Polygon Urbano',
                'description'    => 'Sepeda lipat terawat, rem dan operan gigi normal.',
                'price'          => 1850000,
                'condition'      => 'Very Good',
                'location'       => 'Banjarbaru',
                'brand'          => 'Polygon',
                'model'          => 'Urbano 3',
                'image_url'      => 'assets/images/folding_bike.jpg',
                'is_recommended' => 0,
                'is_latest'      => 1,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
            [
                'category_id'    => $categoryMap['furnitur'],
                'title'          => 'Kursi Kerja Ergonomis Mesh',
                'description'    => 'Kursi kerja sandaran jaring nyaman, hidrolik normal.',
                'price'          => 750000,
                'condition'      => 'Good',
                'location'       => 'Banjarmasin',
                'brand'          => 'Ergotec',
                'model'          => 'Mesh Pro',
                'image_url'      => 'assets/images/office_chair.jpg',
                'is_recommended' => 0,
                'is_latest'      => 1,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
            [
                'category_id'    => $categoryMap['fashion'],
                'title'          => 'Jaket Denim Classic Fit L',
                'description'    => 'Jaket denim ukuran L warna biru klasik, jarang dipakai.',
                'price'          => 185000,
                'condition'      => 'Like New',
                'location'       => 'Martapura',
                'brand'          => 'Levis',
                'model'          => 'Classic Fit L',
                'image_url'      => 'assets/images/denim_jacket.jpg',
                'is_recommended' => 0,
                'is_latest'      => 1,
                'status'         => 'active',
                'created_at'     => $now,
                'updated_at'     => $now,
            ],
        ];

        $this->db->table('products')->insertBatch($products);
    }
}
