<?php

namespace App\Controllers\Api;

use App\Models\CartItemModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class CartController extends ApiController
{
    public function index(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $items = (new CartItemModel())
            ->select('cart_items.id AS cart_item_id, cart_items.is_selected, products.*, users.name AS seller_name')
            ->join('products', 'products.id = cart_items.product_id', 'inner')
            ->join('users', 'users.id = products.user_id', 'left')
            ->where('cart_items.user_id', (int) $auth['id'])
            ->where('products.status', 'active')
            ->orderBy('cart_items.id', 'DESC')
            ->findAll();

        return $this->respondSuccess($items);
    }

    public function add(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productId = (int) ($this->jsonBody()['product_id'] ?? 0);
        $product   = (new ProductModel())->find($productId);

        if ($product === null || $product['status'] !== 'active') {
            return $this->respondError(
                'NOT_FOUND',
                'Produk tidak tersedia.',
                ResponseInterface::HTTP_NOT_FOUND
            );
        }
        if ((int) $product['user_id'] === (int) $auth['id']) {
            return $this->respondError(
                'SELF_PURCHASE_NOT_ALLOWED',
                'Anda tidak dapat membeli barang yang Anda jual sendiri.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $cartModel = new CartItemModel();
        $existing  = $cartModel
            ->where('user_id', (int) $auth['id'])
            ->where('product_id', $productId)
            ->first();

        if ($existing !== null) {
            return $this->respondSuccess([
                'id'         => (int) $existing['id'],
                'product_id' => $productId,
                'added'      => false,
            ]);
        }

        $id = (int) $cartModel->insert([
            'user_id'     => (int) $auth['id'],
            'product_id'  => $productId,
            'is_selected' => 1,
        ]);

        return $this->respondSuccess([
            'id'         => $id,
            'product_id' => $productId,
            'added'      => true,
        ], null, ResponseInterface::HTTP_CREATED);
    }

    public function remove(int $productId): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        (new CartItemModel())
            ->where('user_id', (int) $auth['id'])
            ->where('product_id', $productId)
            ->delete();

        return $this->respondSuccess(['product_id' => $productId, 'removed' => true]);
    }

    public function clear(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        (new CartItemModel())->where('user_id', (int) $auth['id'])->delete();
        return $this->respondSuccess(['cleared' => true]);
    }
}
