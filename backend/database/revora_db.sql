-- Revora Marketplace Database SQL Dump
-- Generated from revora_db for phpMyAdmin / MySQL

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `revora_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `revora_db`;

-- --------------------------------------------------------
-- Table structure for `users`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `username` varchar(80) NOT NULL,
  `email` varchar(160) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `city` varchar(100) NOT NULL DEFAULT 'Banjarmasin',
  `rating` decimal(3,2) NOT NULL DEFAULT 5.00,
  `review_count` int(11) unsigned NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `users`
INSERT INTO `users` (`id`, `name`, `username`, `email`, `password_hash`, `city`, `rating`, `review_count`, `created_at`, `updated_at`) VALUES
('1', 'Feryanto Pratama', 'feryanto', 'feryanto@revora.id', '$2y$10$/cB9G49A/eKqeAqTDK15SO.tF0e8r.Q0tJS9xnjWOF11q2lDGdcBm', 'Banjarmasin', '4.90', '12', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('2', 'Ucup Pratama', 'ucup', 'ucup@revora.id', '$2y$10$/cB9G49A/eKqeAqTDK15SO.tF0e8r.Q0tJS9xnjWOF11q2lDGdcBm', 'Banjarmasin', '4.90', '18', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('3', 'Rina Sari', 'rinasari', 'rina@revora.id', '$2y$10$/cB9G49A/eKqeAqTDK15SO.tF0e8r.Q0tJS9xnjWOF11q2lDGdcBm', 'Banjarbaru', '4.80', '9', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('4', 'Dimas Putra', 'dimasputra', 'dimas@revora.id', '$2y$10$/cB9G49A/eKqeAqTDK15SO.tF0e8r.Q0tJS9xnjWOF11q2lDGdcBm', 'Banjarbaru', '4.70', '6', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('5', 'Nadia Putri', 'nadiaputri', 'nadia@revora.id', '$2y$10$/cB9G49A/eKqeAqTDK15SO.tF0e8r.Q0tJS9xnjWOF11q2lDGdcBm', 'Banjarmasin', '4.80', '11', '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `categories`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `slug` varchar(100) NOT NULL,
  `icon` varchar(100) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `categories`
INSERT INTO `categories` (`id`, `name`, `slug`, `icon`, `created_at`, `updated_at`) VALUES
('1', 'Elektronik', 'elektronik', 'devices', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('2', 'Hobi & Olahraga', 'hobi', 'directions_bike', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('3', 'Furnitur', 'furnitur', 'chair', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('4', 'Fashion', 'fashion', 'checkroom', '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `products`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) unsigned DEFAULT NULL,
  `category_id` int(11) unsigned NOT NULL,
  `title` varchar(160) NOT NULL,
  `description` text DEFAULT NULL,
  `price` bigint(20) unsigned NOT NULL,
  `condition` varchar(50) NOT NULL,
  `location` varchar(100) NOT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `barcode` varchar(80) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `tags` text DEFAULT NULL,
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0,
  `is_latest` tinyint(1) NOT NULL DEFAULT 1,
  `status` varchar(30) NOT NULL DEFAULT 'active',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `category_id` (`category_id`),
  KEY `barcode` (`barcode`),
  CONSTRAINT `products_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `products_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `products`
INSERT INTO `products` (`id`, `user_id`, `category_id`, `title`, `description`, `price`, `condition`, `location`, `brand`, `model`, `barcode`, `image_url`, `tags`, `is_recommended`, `is_latest`, `status`, `created_at`, `updated_at`) VALUES
('1', '2', '1', 'Sony WH-1000XM4 Wireless', 'Headphone wireless noise cancelling kondisi sangat mulus lengkap dengan hard case dan kabel original.', '2150000', 'Like New', 'Banjarmasin', 'Sony', 'WH-1000XM4', '4548736112162', 'assets/images/headphones.jpg', '[\"#headphone\",\"#sony\",\"#wireless\",\"#anc\"]', '1', '0', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('2', '3', '1', 'Kamera Mirrorless Kit 15-45mm', 'Kamera mirrorless ringan siap pakai, lensa bersih bebas jamur, bonus tas kamera.', '4400000', 'Very Good', 'Banjarbaru', 'Canon', 'EOS M50 Kit 15-45mm', '4549292109123', 'assets/images/camera.jpg', '[\"#kamera\",\"#mirrorless\",\"#canon\"]', '1', '0', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('3', '2', '1', 'Keyboard Mekanikal Wireless', 'Keyboard 75% dual mode Bluetooth dan USB-C, switch tactile empuk.', '680000', 'Like New', 'Banjarmasin', 'Keychron', 'K2 V2 Wireless', '6972546100123', 'assets/images/keyboard.jpg', '[\"#keyboard\",\"#mechanical\",\"#wireless\"]', '1', '1', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('4', '4', '2', 'Sepeda Lipat Polygon Urbano', 'Sepeda lipat ringan rangka alloy, rem cakram pakem, siap gowes.', '1850000', 'Very Good', 'Banjarbaru', 'Polygon', 'Urbano 3', NULL, 'assets/images/folding_bike.jpg', '[\"#sepeda\",\"#polygon\",\"#sepedalipat\"]', '0', '1', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('5', '5', '3', 'Kursi Kerja Ergonomis Mesh', 'Kursi kerja sandaran jaring adem, hidrolik dan roda normal.', '750000', 'Good', 'Banjarmasin', 'Ergotec', 'Mesh Pro 820', NULL, 'assets/images/office_chair.jpg', '[\"#kursikerja\",\"#ergonomis\",\"#furnitur\"]', '0', '1', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08'),
('6', '3', '4', 'Jaket Denim Classic Fit L', 'Jaket denim biru klasik ukuran L, bahan tebal nyaman.', '185000', 'Like New', 'Martapura', 'Levis', 'Trucker Classic L', NULL, 'assets/images/denim_jacket.jpg', '[\"#jaket\",\"#denim\",\"#fashion\"]', '0', '1', 'active', '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `wishlists`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `wishlists`;
CREATE TABLE `wishlists` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) unsigned NOT NULL,
  `product_id` int(11) unsigned NOT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id_product_id` (`user_id`,`product_id`),
  KEY `wishlists_product_id_foreign` (`product_id`),
  CONSTRAINT `wishlists_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `wishlists_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------
-- Table structure for `cart_items`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `cart_items`;
CREATE TABLE `cart_items` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) unsigned NOT NULL,
  `product_id` int(11) unsigned NOT NULL,
  `is_selected` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id_product_id` (`user_id`,`product_id`),
  KEY `cart_items_product_id_foreign` (`product_id`),
  CONSTRAINT `cart_items_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `cart_items_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `cart_items`
INSERT INTO `cart_items` (`id`, `user_id`, `product_id`, `is_selected`, `created_at`, `updated_at`) VALUES
('1', '1', '1', '1', '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `conversations`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `conversations`;
CREATE TABLE `conversations` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `product_id` int(11) unsigned NOT NULL,
  `buyer_id` int(11) unsigned NOT NULL,
  `seller_id` int(11) unsigned NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `product_id_buyer_id` (`product_id`,`buyer_id`),
  KEY `conversations_buyer_id_foreign` (`buyer_id`),
  KEY `conversations_seller_id_foreign` (`seller_id`),
  CONSTRAINT `conversations_buyer_id_foreign` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `conversations_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `conversations_seller_id_foreign` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `conversations`
INSERT INTO `conversations` (`id`, `product_id`, `buyer_id`, `seller_id`, `created_at`, `updated_at`) VALUES
('1', '1', '1', '2', '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `messages`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `conversation_id` int(11) unsigned NOT NULL,
  `sender_id` int(11) unsigned NOT NULL,
  `content` text NOT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `messages_sender_id_foreign` (`sender_id`),
  KEY `conversation_id` (`conversation_id`),
  CONSTRAINT `messages_conversation_id_foreign` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `messages_sender_id_foreign` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `messages`
INSERT INTO `messages` (`id`, `conversation_id`, `sender_id`, `content`, `created_at`) VALUES
('1', '1', '1', 'Halo kak, headphone Sony WH-1000XM4 nya masih ada?', '2026-12-15 03:18:08'),
('2', '1', '2', 'Masih ready kak! Bisa COD area Banjarmasin dan verifikasi QR di aplikasi.', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `orders`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `buyer_id` int(11) unsigned NOT NULL,
  `seller_id` int(11) unsigned NOT NULL,
  `product_id` int(11) unsigned NOT NULL,
  `price` bigint(20) unsigned NOT NULL,
  `delivery_method` varchar(80) NOT NULL DEFAULT 'COD (Ketemu Langsung)',
  `status` varchar(40) NOT NULL DEFAULT 'pending_handover',
  `handover_token` varchar(40) NOT NULL,
  `handover_confirmed_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `handover_token` (`handover_token`),
  KEY `orders_product_id_foreign` (`product_id`),
  KEY `buyer_id` (`buyer_id`),
  KEY `seller_id` (`seller_id`),
  CONSTRAINT `orders_buyer_id_foreign` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `orders_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `orders_seller_id_foreign` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `orders`
INSERT INTO `orders` (`id`, `buyer_id`, `seller_id`, `product_id`, `price`, `delivery_method`, `status`, `handover_token`, `handover_confirmed_at`, `created_at`, `updated_at`) VALUES
('1', '1', '2', '1', '2150000', 'COD (Ketemu Langsung)', 'pending_handover', 'REV-COD-8492', NULL, '2026-12-15 03:18:08', '2026-12-15 03:18:08');

-- --------------------------------------------------------
-- Table structure for `ml_scan_results`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `ml_scan_results`;
CREATE TABLE `ml_scan_results` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) unsigned NOT NULL,
  `feature_type` varchar(40) NOT NULL,
  `summary` varchar(255) NOT NULL,
  `confidence` decimal(4,2) NOT NULL DEFAULT 0.90,
  `tags` text DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `ml_scan_results_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `ml_scan_results`
INSERT INTO `ml_scan_results` (`id`, `user_id`, `feature_type`, `summary`, `confidence`, `tags`, `created_at`) VALUES
('1', '1', 'IMAGE_LABEL', 'Sony WH-1000XM4 · Elektronik (92%)', '0.92', '[\"#elektronik\",\"#headphone\",\"#wireless\"]', '2026-12-15 03:18:08'),
('2', '1', 'BARCODE', 'Barcode 4548736112162 · Sony WH-1000XM4 Wireless', '1.00', '[\"#sony\",\"#headphone\"]', '2026-12-15 03:18:08'),
('3', '1', 'IMAGE_LABEL', 'Sony WH-1000XM4 · Elektronik (93%)', '0.93', '[\"#elektronik\",\"#headphone\",\"#sony\",\"#wireless\"]', '2026-12-15 03:49:18');

-- --------------------------------------------------------
-- Table structure for `migrations`
-- --------------------------------------------------------
DROP TABLE IF EXISTS `migrations`;
CREATE TABLE `migrations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `version` varchar(255) NOT NULL,
  `class` varchar(255) NOT NULL,
  `group` varchar(255) NOT NULL,
  `namespace` varchar(255) NOT NULL,
  `time` int(11) NOT NULL,
  `batch` int(11) unsigned NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dumping data for `migrations`
INSERT INTO `migrations` (`id`, `version`, `class`, `group`, `namespace`, `time`, `batch`) VALUES
('1', '2026-12-13-000000', 'App\\Database\\Migrations\\CreateUsersTable', 'default', 'App', '1797304687', '1'),
('2', '2026-12-13-000001', 'App\\Database\\Migrations\\CreateCategoriesTable', 'default', 'App', '1797304687', '1'),
('3', '2026-12-13-000002', 'App\\Database\\Migrations\\CreateProductsTable', 'default', 'App', '1797304687', '1'),
('4', '2026-12-13-000003', 'App\\Database\\Migrations\\CreateWishlistsAndCartTables', 'default', 'App', '1797304687', '1'),
('5', '2026-12-13-000004', 'App\\Database\\Migrations\\CreateChatTables', 'default', 'App', '1797304687', '1'),
('6', '2026-12-13-000005', 'App\\Database\\Migrations\\CreateOrdersTable', 'default', 'App', '1797304687', '1'),
('7', '2026-12-13-000006', 'App\\Database\\Migrations\\CreateMlScanResultsTable', 'default', 'App', '1797304687', '1');

SET FOREIGN_KEY_CHECKS = 1;
