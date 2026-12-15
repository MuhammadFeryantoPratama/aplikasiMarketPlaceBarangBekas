<?php

namespace App\Controllers\Api;

use App\Models\ProductModel;
use App\Models\ReportModel;
use CodeIgniter\HTTP\ResponseInterface;

class ReportController extends ApiController
{
    public function index(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $reports = (new ReportModel())
            ->where('reporter_id', (int) $auth['id'])
            ->orderBy('id', 'DESC')
            ->findAll();

        return $this->respondSuccess($reports);
    }

    public function create(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body           = $this->jsonBody();
        $productId      = isset($body['product_id']) ? (int) $body['product_id'] : null;
        $reportedUserId = isset($body['reported_user_id']) ? (int) $body['reported_user_id'] : null;
        $reason         = trim((string) ($body['reason'] ?? ''));
        $description    = trim((string) ($body['description'] ?? ''));

        if ($reason === '' || ($productId === null && $reportedUserId === null)) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Alasan laporan dan target (product_id atau reported_user_id) wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        if ($productId !== null) {
            $product = (new ProductModel())->find($productId);
            if ($product === null) {
                return $this->respondError('NOT_FOUND', 'Produk yang dilaporkan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
            }
            if ($reportedUserId === null && $product['user_id'] !== null) {
                $reportedUserId = (int) $product['user_id'];
            }
        }

        $model = new ReportModel();
        $id    = (int) $model->insert([
            'reporter_id'      => (int) $auth['id'],
            'product_id'       => $productId,
            'reported_user_id' => $reportedUserId,
            'reason'           => $reason,
            'description'      => $description === '' ? null : $description,
            'status'           => 'open',
            'created_at'       => date('Y-m-d H:i:s'),
        ]);

        return $this->respondSuccess($model->find($id), null, ResponseInterface::HTTP_CREATED);
    }
}
