<?php

namespace App\Controllers\Api;

use App\Models\MlScanResultModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class MlController extends ApiController
{
    public function scanResults(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $records = (new MlScanResultModel())
            ->where('user_id', (int) $auth['id'])
            ->orderBy('id', 'DESC')
            ->findAll();

        foreach ($records as &$record) {
            $decoded        = json_decode((string) ($record['tags'] ?? '[]'), true);
            $record['tags'] = is_array($decoded) ? $decoded : [];
        }

        return $this->respondSuccess($records);
    }

    public function storeScanResult(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body        = $this->jsonBody();
        $featureType = trim((string) ($body['feature_type'] ?? 'IMAGE_LABEL'));
        $summary     = trim((string) ($body['summary'] ?? ''));

        if ($summary === '') {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Ringkasan hasil scan wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $tags     = $body['tags'] ?? [];
        $tagsJson = is_array($tags) ? (string) json_encode(array_values($tags)) : '[]';

        $model = new MlScanResultModel();
        $id    = (int) $model->insert([
            'user_id'      => (int) $auth['id'],
            'feature_type' => $featureType,
            'summary'      => $summary,
            'confidence'   => (float) ($body['confidence'] ?? 0.90),
            'tags'         => $tagsJson,
            'created_at'   => date('Y-m-d H:i:s'),
        ]);

        return $this->respondSuccess($model->find($id), null, ResponseInterface::HTTP_CREATED);
    }

    public function deleteScanResult(int $id): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $model  = new MlScanResultModel();
        $record = $model->find($id);
        if ($record === null) {
            return $this->respondError('NOT_FOUND', 'Riwayat scan tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }
        if ((int) $record['user_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Akses riwayat scan ditolak.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $model->delete($id);
        return $this->respondSuccess(['id' => $id, 'deleted' => true]);
    }

    public function lookupBarcode(string $code): ResponseInterface
    {
        $product = (new ProductModel())
            ->select('products.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('categories', 'categories.id = products.category_id', 'left')
            ->where('products.barcode', trim($code))
            ->first();

        if ($product === null) {
            return $this->respondError(
                'CATALOG_NOT_FOUND',
                'Barcode belum ditemukan di katalog.',
                ResponseInterface::HTTP_NOT_FOUND
            );
        }

        return $this->respondSuccess($product);
    }
}
