<?php

namespace App\Controllers\Api;

use App\Models\ProductModel;
use App\Models\WishlistModel;
use CodeIgniter\HTTP\ResponseInterface;

class WishlistController extends ApiController
{
    public function index(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $items = (new WishlistModel())
            ->select('wishlists.id AS wishlist_id, products.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('products', 'products.id = wishlists.product_id', 'inner')
            ->join('categories', 'categories.id = products.category_id', 'left')
            ->where('wishlists.user_id', (int) $auth['id'])
            ->where('products.status !=', 'deleted')
            ->orderBy('wishlists.id', 'DESC')
            ->findAll();

        return $this->respondSuccess($items);
    }

    public function toggle(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productId = (int) ($this->jsonBody()['product_id'] ?? 0);
        if ($productId <= 0 || (new ProductModel())->find($productId) === null) {
            return $this->respondError(
                'NOT_FOUND',
                'Produk tidak ditemukan.',
                ResponseInterface::HTTP_NOT_FOUND
            );
        }

        $wishlistModel = new WishlistModel();
        $existing      = $wishlistModel
            ->where('user_id', (int) $auth['id'])
            ->where('product_id', $productId)
            ->first();

        if ($existing !== null) {
            $wishlistModel->delete((int) $existing['id']);
            return $this->respondSuccess([
                'product_id'  => $productId,
                'is_favorite' => false,
            ]);
        }

        $wishlistModel->insert([
            'user_id'    => (int) $auth['id'],
            'product_id' => $productId,
            'created_at' => date('Y-m-d H:i:s'),
        ]);

        return $this->respondSuccess([
            'product_id'  => $productId,
            'is_favorite' => true,
        ], null, ResponseInterface::HTTP_CREATED);
    }
}
