<?php

namespace App\Controllers\Api;

use App\Models\CartItemModel;
use App\Models\OrderModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class OrderController extends ApiController
{
    public function index(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $userId = (int) $auth['id'];
        $orders = (new OrderModel())
            ->select(
                'orders.*, products.title AS product_title, products.image_url AS product_image_url, '
                . 'products.location AS product_location, seller.name AS seller_name'
            )
            ->join('products', 'products.id = orders.product_id', 'inner')
            ->join('users AS seller', 'seller.id = orders.seller_id', 'left')
            ->groupStart()
            ->where('orders.buyer_id', $userId)
            ->orWhere('orders.seller_id', $userId)
            ->groupEnd()
            ->orderBy('orders.id', 'DESC')
            ->findAll();

        $orders = array_map(
            fn (array $row): array => $this->formatOrder($row),
            $orders
        );

        return $this->respondSuccess($orders);
    }

    public function create(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body       = $this->jsonBody();
        $productIds = $body['product_ids'] ?? [];
        if (! is_array($productIds) || $productIds === []) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Daftar product_ids wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $buyerId      = (int) $auth['id'];
        $productModel = new ProductModel();
        $orderModel   = new OrderModel();
        $cartModel    = new CartItemModel();
        $created      = [];

        foreach ($productIds as $rawId) {
            $productId = (int) $rawId;
            $product   = $productModel->find($productId);
            if ($product === null || $product['status'] !== 'active') {
                continue;
            }
            if ((int) $product['user_id'] === $buyerId) {
                return $this->respondError(
                    'SELF_PURCHASE_NOT_ALLOWED',
                    'Anda tidak dapat memesan barang yang Anda jual sendiri.',
                    ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
                );
            }

            $token   = 'REV-COD-' . random_int(1000, 9999);
            $orderId = (int) $orderModel->insert([
                'buyer_id'        => $buyerId,
                'seller_id'       => (int) ($product['user_id'] ?? $buyerId),
                'product_id'      => $productId,
                'price'           => (int) $product['price'],
                'delivery_method' => 'COD (Ketemu Langsung)',
                'status'          => 'pending_handover',
                'handover_token'  => $token,
            ]);

            $cartModel
                ->where('user_id', $buyerId)
                ->where('product_id', $productId)
                ->delete();

            $created[] = $this->formatOrder($orderModel->find($orderId));
        }

        if ($created === []) {
            return $this->respondError(
                'NO_VALID_PRODUCTS',
                'Tidak ada produk aktif yang bisa dipesan.',
                ResponseInterface::HTTP_BAD_REQUEST
            );
        }

        return $this->respondSuccess($created, null, ResponseInterface::HTTP_CREATED);
    }

    public function confirmHandover(int $orderId): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $orderModel = new OrderModel();
        $order      = $orderModel->find($orderId);
        if ($order === null) {
            return $this->respondError('NOT_FOUND', 'Pesanan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        $userId = (int) $auth['id'];
        if ((int) $order['buyer_id'] !== $userId) {
            return $this->respondError(
                'FORBIDDEN',
                'Hanya pembeli yang dapat mengonfirmasi serah terima COD.',
                ResponseInterface::HTTP_FORBIDDEN
            );
        }

        if ($order['status'] === 'completed') {
            return $this->respondError(
                'ALREADY_COMPLETED',
                'Token serah terima sudah digunakan sebelumnya.',
                ResponseInterface::HTTP_CONFLICT
            );
        }

        $token = strtoupper(trim((string) ($this->jsonBody()['token'] ?? '')));
        if ($token === '' || ! hash_equals(strtoupper((string) $order['handover_token']), $token)) {
            return $this->respondError(
                'INVALID_HANDOVER_TOKEN',
                'Token QR serah terima tidak valid.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $orderModel->update($orderId, [
            'status'                => 'completed',
            'handover_confirmed_at' => date('Y-m-d H:i:s'),
        ]);

        return $this->respondSuccess($this->formatOrder($orderModel->find($orderId)));
    }

    /**
     * @param array<string, mixed>|null $row
     * @return array<string, mixed>
     */
    private function formatOrder(?array $row): array
    {
        if ($row === null) {
            return [];
        }
        $row['id']         = (int) $row['id'];
        $row['buyer_id']   = (int) $row['buyer_id'];
        $row['seller_id']  = (int) $row['seller_id'];
        $row['product_id'] = (int) $row['product_id'];
        $row['price']      = (int) $row['price'];

        return $row;
    }
}
