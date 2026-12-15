<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function (RouteCollection $routes): void {
    $routes->options('(:any)', static fn () => response()->setStatusCode(204));

    $routes->get('health', 'HealthController::index');

    // Auth & Users
    $routes->post('auth/register', 'AuthController::register');
    $routes->post('auth/login', 'AuthController::login');
    $routes->get('auth/me', 'AuthController::me');
    $routes->patch('users/me', 'AuthController::updateProfile');

    // Categories & Products (CRUD)
    $routes->get('categories', 'CategoryController::index');
    $routes->get('products', 'ProductController::index');
    $routes->get('products/(:num)', 'ProductController::show/$1');
    $routes->post('products', 'ProductController::create');
    $routes->patch('products/(:num)', 'ProductController::update/$1');
    $routes->patch('products/(:num)/status', 'ProductController::updateStatus/$1');
    $routes->post('products/(:num)/images', 'ProductController::uploadImage/$1');
    $routes->delete('products/(:num)', 'ProductController::delete/$1');

    // Price Suggestions
    $routes->get('price-suggestions', 'PriceSuggestionController::index');

    // Moderation Reports & Seller Reviews
    $routes->get('reports', 'ReportController::index');
    $routes->post('reports', 'ReportController::create');
    $routes->post('orders/(:num)/review', 'ReviewController::create/$1');
    $routes->get('users/(:num)/reviews', 'ReviewController::forUser/$1');

    // Wishlist
    $routes->get('wishlist', 'WishlistController::index');
    $routes->post('wishlist/toggle', 'WishlistController::toggle');

    // Cart
    $routes->get('cart', 'CartController::index');
    $routes->post('cart', 'CartController::add');
    $routes->delete('cart/(:num)', 'CartController::remove/$1');
    $routes->delete('cart', 'CartController::clear');

    // Chat
    $routes->get('conversations', 'ChatController::conversations');
    $routes->post('conversations', 'ChatController::createConversation');
    $routes->get('conversations/(:num)/messages', 'ChatController::messages/$1');
    $routes->post('conversations/(:num)/messages', 'ChatController::sendMessage/$1');

    // Orders & COD QR Handover
    $routes->get('orders', 'OrderController::index');
    $routes->post('orders', 'OrderController::create');
    $routes->post('orders/(:num)/confirm-handover', 'OrderController::confirmHandover/$1');

    // ML Kit Scan History & Barcode Catalog
    $routes->get('ml/label-mappings', 'MlController::labelMappings');
    $routes->get('ml/scan-results', 'MlController::scanResults');
    $routes->post('ml/scan-results', 'MlController::storeScanResult');
    $routes->patch('ml/scan-results/(:num)', 'MlController::updateFeedback/$1');
    $routes->delete('ml/scan-results/(:num)', 'MlController::deleteScanResult/$1');
    $routes->get('catalog/barcode/(:segment)', 'MlController::lookupBarcode/$1');
    $routes->post('catalog', 'MlController::createCatalogItem');
});
