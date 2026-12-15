<?php

namespace App\Controllers\Api;

use App\Models\OrderModel;
use App\Models\ReviewModel;
use App\Models\UserModel;
use CodeIgniter\HTTP\ResponseInterface;

class ReviewController extends ApiController
{
    public function create(int $orderId): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $order = (new OrderModel())->find($orderId);
        if ($order === null) {
            return $this->respondError('NOT_FOUND', 'Pesanan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        if ((int) $order['buyer_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Hanya pembeli yang dapat memberi ulasan.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $statusNormalized = strtolower((string) $order['status']);
        if (! in_array($statusNormalized, ['selesai', 'completed'], true)) {
            return $this->respondError(
                'ORDER_NOT_COMPLETED',
                'Ulasan hanya dapat dikirim setelah serah terima pesanan selesai.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $reviewModel = new ReviewModel();
        if ($reviewModel->where('order_id', $orderId)->first() !== null) {
            return $this->respondError('ALREADY_REVIEWED', 'Pesanan ini sudah diberi ulasan.', ResponseInterface::HTTP_CONFLICT);
        }

        $body    = $this->jsonBody();
        $rating  = (int) ($body['rating'] ?? 0);
        $comment = trim((string) ($body['comment'] ?? ''));

        if ($rating < 1 || $rating > 5) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Rating wajib bernilai antara 1 hingga 5.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $sellerId = (int) $order['seller_id'];
        $id       = (int) $reviewModel->insert([
            'order_id'         => $orderId,
            'reviewer_id'      => (int) $auth['id'],
            'reviewed_user_id' => $sellerId,
            'rating'           => $rating,
            'comment'          => $comment === '' ? null : $comment,
            'created_at'       => date('Y-m-d H:i:s'),
        ]);

        // Recompute seller aggregate rating and review_count
        $sellerReviews = $reviewModel->where('reviewed_user_id', $sellerId)->findAll();
        $count         = count($sellerReviews);
        $avg           = $count > 0
            ? round(array_sum(array_map(static fn (array $r): int => (int) $r['rating'], $sellerReviews)) / $count, 2)
            : 5.0;

        (new UserModel())->update($sellerId, [
            'rating'       => $avg,
            'review_count' => $count,
        ]);

        return $this->respondSuccess([
            'review'         => $reviewModel->find($id),
            'seller_rating'  => $avg,
            'review_count'   => $count,
        ], null, ResponseInterface::HTTP_CREATED);
    }

    public function forUser(int $userId): ResponseInterface
    {
        $user = (new UserModel())->find($userId);
        if ($user === null) {
            return $this->respondError('NOT_FOUND', 'Pengguna tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }

        $reviews = (new ReviewModel())
            ->select('reviews.*, users.name AS reviewer_name')
            ->join('users', 'users.id = reviews.reviewer_id', 'left')
            ->where('reviews.reviewed_user_id', $userId)
            ->orderBy('reviews.id', 'DESC')
            ->findAll();

        return $this->respondSuccess($reviews, [
            'user_id'        => $userId,
            'average_rating' => (float) $user['rating'],
            'review_count'   => (int) $user['review_count'],
        ]);
    }
}
