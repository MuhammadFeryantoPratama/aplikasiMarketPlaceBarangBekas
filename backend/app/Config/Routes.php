<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function (RouteCollection $routes): void {
    $routes->options('(:any)', static fn () => response()->setStatusCode(204));

    $routes->get('health', 'HealthController::index');
    $routes->get('categories', 'CategoryController::index');
    $routes->get('products', 'ProductController::index');
    $routes->get('products/(:num)', 'ProductController::show/$1');
});
