<?php

namespace App\Controllers\Api;

use App\Models\ConversationModel;
use App\Models\MessageModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class ChatController extends ApiController
{
    public function conversations(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $userId = (int) $auth['id'];
        $rows   = (new ConversationModel())
            ->select(
                'conversations.*, products.title AS product_title, products.price AS product_price, products.image_url AS product_image_url, '
                . 'buyer.name AS buyer_name, seller.name AS seller_name, seller.city AS seller_city'
            )
            ->join('products', 'products.id = conversations.product_id', 'inner')
            ->join('users AS buyer', 'buyer.id = conversations.buyer_id', 'inner')
            ->join('users AS seller', 'seller.id = conversations.seller_id', 'inner')
            ->groupStart()
            ->where('conversations.buyer_id', $userId)
            ->orWhere('conversations.seller_id', $userId)
            ->groupEnd()
            ->orderBy('conversations.updated_at', 'DESC')
            ->findAll();

        $messageModel = new MessageModel();
        foreach ($rows as &$row) {
            $last = $messageModel
                ->where('conversation_id', (int) $row['id'])
                ->orderBy('id', 'DESC')
                ->first();
            $row['last_message'] = $last['content'] ?? '';
            $row['last_time']    = $last['created_at'] ?? $row['updated_at'];
        }

        return $this->respondSuccess($rows);
    }

    public function createConversation(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productId = (int) ($this->jsonBody()['product_id'] ?? 0);
        $product   = (new ProductModel())->find($productId);
        if ($product === null) {
            return $this->respondError('NOT_FOUND', 'Produk tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        $buyerId  = (int) $auth['id'];
        $sellerId = (int) ($product['user_id'] ?? $buyerId);

        $convModel = new ConversationModel();
        $existing  = $convModel
            ->where('product_id', $productId)
            ->where('buyer_id', $buyerId)
            ->first();

        if ($existing !== null) {
            return $this->respondSuccess($existing);
        }

        $convId = (int) $convModel->insert([
            'product_id' => $productId,
            'buyer_id'   => $buyerId,
            'seller_id'  => $sellerId,
        ]);

        return $this->respondSuccess(
            $convModel->find($convId),
            null,
            ResponseInterface::HTTP_CREATED
        );
    }

    public function messages(int $conversationId): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $conversation = (new ConversationModel())->find($conversationId);
        if ($conversation === null) {
            return $this->respondError('NOT_FOUND', 'Percakapan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        $userId = (int) $auth['id'];
        if ((int) $conversation['buyer_id'] !== $userId && (int) $conversation['seller_id'] !== $userId) {
            return $this->respondError('FORBIDDEN', 'Akses percakapan ditolak.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $messages = (new MessageModel())
            ->where('conversation_id', $conversationId)
            ->orderBy('id', 'ASC')
            ->findAll();

        return $this->respondSuccess($messages);
    }

    public function sendMessage(int $conversationId): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $convModel    = new ConversationModel();
        $conversation = $convModel->find($conversationId);
        if ($conversation === null) {
            return $this->respondError('NOT_FOUND', 'Percakapan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        $userId = (int) $auth['id'];
        if ((int) $conversation['buyer_id'] !== $userId && (int) $conversation['seller_id'] !== $userId) {
            return $this->respondError('FORBIDDEN', 'Akses percakapan ditolak.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $content = trim((string) ($this->jsonBody()['content'] ?? ''));
        if ($content === '') {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Isi pesan tidak boleh kosong.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $messageModel = new MessageModel();
        $messageId    = (int) $messageModel->insert([
            'conversation_id' => $conversationId,
            'sender_id'       => $userId,
            'content'         => $content,
            'created_at'      => date('Y-m-d H:i:s'),
        ]);

        $convModel->update($conversationId, ['updated_at' => date('Y-m-d H:i:s')]);

        return $this->respondSuccess(
            $messageModel->find($messageId),
            null,
            ResponseInterface::HTTP_CREATED
        );
    }
}
