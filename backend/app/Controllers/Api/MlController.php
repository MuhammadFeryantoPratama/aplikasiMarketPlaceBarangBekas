<?php

namespace App\Controllers\Api;

use App\Models\CategoryModel;
use App\Models\MlLabelMappingModel;
use App\Models\MlScanResultModel;
use App\Models\ProductCatalogModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class MlController extends ApiController
{
    public function labelMappings(): ResponseInterface
    {
        $rows = (new MlLabelMappingModel())
            ->select('ml_label_mappings.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('categories', 'categories.id = ml_label_mappings.category_id', 'left')
            ->orderBy('ml_label_mappings.label', 'ASC')
            ->findAll();

        foreach ($rows as &$row) {
            $row['id']             = (int) $row['id'];
            $row['category_id']    = (int) $row['category_id'];
            $row['weight']         = (float) $row['weight'];
            $row['min_confidence'] = (float) $row['min_confidence'];
        }

        return $this->respondSuccess($rows);
    }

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

        $formatted = array_map(fn (array $row): array => $this->formatScanRecord($row), $records);

        return $this->respondSuccess($formatted);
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

        $tags            = $body['tags'] ?? [];
        $tagsJson        = is_array($tags) ? (string) json_encode(array_values($tags)) : '[]';
        $rawResult       = $body['raw_result'] ?? null;
        $processedResult = $body['processed_result'] ?? null;
        $rawJson         = is_array($rawResult) ? (string) json_encode($rawResult) : (is_string($rawResult) ? $rawResult : null);
        $processedJson   = is_array($processedResult) ? (string) json_encode($processedResult) : (is_string($processedResult) ? $processedResult : null);

        $accepted = null;
        if (array_key_exists('accepted', $body) && $body['accepted'] !== null) {
            $accepted = filter_var($body['accepted'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
        }

        $correctedCategoryId = isset($body['corrected_category_id']) ? (int) $body['corrected_category_id'] : null;
        $productId           = isset($body['product_id']) ? (int) $body['product_id'] : null;

        $model = new MlScanResultModel();
        $id    = (int) $model->insert([
            'user_id'               => (int) $auth['id'],
            'product_id'            => $productId,
            'feature_type'          => $featureType,
            'summary'               => $summary,
            'confidence'            => (float) ($body['confidence'] ?? 0.90),
            'tags'                  => $tagsJson,
            'raw_result'            => $rawJson,
            'processed_result'      => $processedJson,
            'accepted'              => $accepted,
            'corrected_category_id' => $correctedCategoryId,
            'created_at'            => date('Y-m-d H:i:s'),
        ]);

        return $this->respondSuccess($this->formatScanRecord($model->find($id)), null, ResponseInterface::HTTP_CREATED);
    }

    public function updateFeedback(int $id): ResponseInterface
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

        $body   = $this->jsonBody();
        $update = [];
        if (array_key_exists('accepted', $body) && $body['accepted'] !== null) {
            $update['accepted'] = filter_var($body['accepted'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
        }
        if (array_key_exists('corrected_category_id', $body)) {
            $update['corrected_category_id'] = $body['corrected_category_id'] !== null
                ? (int) $body['corrected_category_id']
                : null;
        }
        if (array_key_exists('product_id', $body)) {
            $update['product_id'] = $body['product_id'] !== null
                ? (int) $body['product_id']
                : null;
        }

        if ($update !== []) {
            $model->update($id, $update);
        }

        return $this->respondSuccess($this->formatScanRecord($model->find($id)));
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
        $trimmedCode = trim($code);
        $catalogItem = (new ProductCatalogModel())
            ->select('product_catalog.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('categories', 'categories.id = product_catalog.category_id', 'left')
            ->where('product_catalog.barcode', $trimmedCode)
            ->first();

        $activeListings = (new ProductModel())
            ->select('id, title, price, location, status')
            ->where('barcode', $trimmedCode)
            ->where('status', 'active')
            ->findAll();

        if ($catalogItem !== null) {
            $catalogItem['id']                     = (int) $catalogItem['id'];
            $catalogItem['category_id']            = (int) $catalogItem['category_id'];
            $catalogItem['duplicate_active_count'] = count($activeListings);
            $catalogItem['duplicate_warning']      = count($activeListings) > 0;
            $catalogItem['active_listings']        = $activeListings;
            return $this->respondSuccess($catalogItem);
        }

        $product = (new ProductModel())
            ->select('products.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('categories', 'categories.id = products.category_id', 'left')
            ->where('products.barcode', $trimmedCode)
            ->first();

        if ($product !== null) {
            $product['name']                   = $product['title'];
            $product['specs']                  = $product['description'] ?? '';
            $product['duplicate_active_count'] = count($activeListings);
            $product['duplicate_warning']      = count($activeListings) > 0;
            $product['active_listings']        = $activeListings;
            return $this->respondSuccess($product);
        }

        return $this->respondError(
            'CATALOG_NOT_FOUND',
            'Barcode belum ditemukan di katalog.',
            ResponseInterface::HTTP_NOT_FOUND
        );
    }

    public function createCatalogItem(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body         = $this->jsonBody();
        $barcode      = trim((string) ($body['barcode'] ?? ''));
        $brand        = trim((string) ($body['brand'] ?? ''));
        $name         = trim((string) ($body['name'] ?? ''));
        $specs        = trim((string) ($body['specs'] ?? ''));
        $categoryId   = (int) ($body['category_id'] ?? 0);
        $categorySlug = trim((string) ($body['category_slug'] ?? ''));

        if ($categoryId <= 0 && $categorySlug !== '') {
            $category = (new CategoryModel())->where('slug', $categorySlug)->first();
            if ($category !== null) {
                $categoryId = (int) $category['id'];
            }
        }

        if ($barcode === '' || $brand === '' || $name === '' || $categoryId <= 0) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Barcode, merek, nama produk, dan kategori wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $catalogModel = new ProductCatalogModel();
        $existing     = $catalogModel->where('barcode', $barcode)->first();
        if ($existing !== null) {
            return $this->respondError(
                'DUPLICATE_BARCODE',
                'Barcode sudah terdaftar di katalog.',
                ResponseInterface::HTTP_CONFLICT
            );
        }

        $id = (int) $catalogModel->insert([
            'barcode'     => $barcode,
            'brand'       => $brand,
            'name'        => $name,
            'category_id' => $categoryId,
            'specs'       => $specs === '' ? null : $specs,
            'created_by'  => (int) $auth['id'],
        ]);

        $created = $catalogModel
            ->select('product_catalog.*, categories.name AS category_name, categories.slug AS category_slug')
            ->join('categories', 'categories.id = product_catalog.category_id', 'left')
            ->where('product_catalog.id', $id)
            ->first();

        return $this->respondSuccess($created, null, ResponseInterface::HTTP_CREATED);
    }

    /**
     * @param array<string, mixed> $record
     * @return array<string, mixed>
     */
    private function formatScanRecord(array $record): array
    {
        $decodedTags      = json_decode((string) ($record['tags'] ?? '[]'), true);
        $decodedRaw       = json_decode((string) ($record['raw_result'] ?? ''), true);
        $decodedProcessed = json_decode((string) ($record['processed_result'] ?? ''), true);

        $record['id']                    = (int) $record['id'];
        $record['user_id']               = (int) $record['user_id'];
        $record['product_id']            = isset($record['product_id']) ? (int) $record['product_id'] : null;
        $record['confidence']            = (float) ($record['confidence'] ?? 0);
        $record['tags']                  = is_array($decodedTags) ? $decodedTags : [];
        $record['raw_result']            = is_array($decodedRaw) ? $decodedRaw : $record['raw_result'];
        $record['processed_result']      = is_array($decodedProcessed) ? $decodedProcessed : $record['processed_result'];
        $record['accepted']              = isset($record['accepted']) ? (bool) (int) $record['accepted'] : null;
        $record['corrected_category_id'] = isset($record['corrected_category_id']) ? (int) $record['corrected_category_id'] : null;

        return $record;
    }
}
