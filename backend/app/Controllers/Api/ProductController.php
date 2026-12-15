<?php

namespace App\Controllers\Api;

use App\Models\CategoryModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;
use Throwable;

class ProductController extends ApiController
{
    public function index(): ResponseInterface
    {
        try {
            $page         = max(1, (int) ($this->request->getGet('page') ?? 1));
            $limit        = min(50, max(1, (int) ($this->request->getGet('limit') ?? 20)));
            $query        = trim((string) ($this->request->getGet('q') ?? ''));
            $categorySlug = trim((string) ($this->request->getGet('category') ?? ''));
            $condition    = trim((string) ($this->request->getGet('condition') ?? ''));
            $sort         = trim((string) ($this->request->getGet('sort') ?? 'newest'));
            $recommended  = $this->request->getGet('recommended');
            $latest       = $this->request->getGet('latest');
            $mine         = $this->request->getGet('mine');

            $model = $this->baseProductQuery();

            if ($mine !== null && filter_var($mine, FILTER_VALIDATE_BOOLEAN)) {
                $auth = $this->requireAuth();
                if ($auth instanceof ResponseInterface) {
                    return $auth;
                }
                $model->where('products.user_id', (int) $auth['id'])
                    ->where('products.status !=', 'deleted');
            } else {
                $model->where('products.status', 'active');
            }

            if ($categorySlug !== '' && $categorySlug !== 'all') {
                $model->where('categories.slug', $categorySlug);
            }

            if ($condition !== '' && $condition !== 'Semua') {
                $model->where('products.condition', $condition);
            }

            if ($query !== '') {
                $model->groupStart()
                    ->like('products.title', $query)
                    ->orLike('products.location', $query)
                    ->orLike('products.brand', $query)
                    ->groupEnd();
            }

            if ($recommended !== null) {
                $model->where('products.is_recommended', (int) filter_var($recommended, FILTER_VALIDATE_BOOLEAN));
            }

            if ($latest !== null) {
                $model->where('products.is_latest', (int) filter_var($latest, FILTER_VALIDATE_BOOLEAN));
            }

            $total = $model->countAllResults(false);

            match ($sort) {
                'price_asc'  => $model->orderBy('products.price', 'ASC'),
                'price_desc' => $model->orderBy('products.price', 'DESC'),
                default      => $model->orderBy('products.id', 'DESC'),
            };

            $items = array_map(
                fn (array $row): array => $this->formatProduct($row),
                $model->findAll($limit, ($page - 1) * $limit)
            );

            return $this->respondSuccess($items, [
                'page'  => $page,
                'limit' => $limit,
                'total' => $total,
            ]);
        } catch (Throwable) {
            return $this->respondError(
                'DATABASE_ERROR',
                'Gagal memuat produk.',
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }
    }

    public function show(int $id): ResponseInterface
    {
        try {
            $row = $this->baseProductQuery()
                ->where('products.id', $id)
                ->first();

            if ($row === null) {
                return $this->respondError(
                    'NOT_FOUND',
                    'Produk tidak ditemukan.',
                    ResponseInterface::HTTP_NOT_FOUND
                );
            }

            return $this->respondSuccess($this->formatProduct($row));
        } catch (Throwable) {
            return $this->respondError(
                'DATABASE_ERROR',
                'Gagal memuat detail produk.',
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }
    }

    public function create(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body        = $this->jsonBody();
        $title       = trim((string) ($body['title'] ?? ''));
        $price       = (int) ($body['price'] ?? 0);
        $condition   = trim((string) ($body['condition'] ?? 'Good'));
        $location    = trim((string) ($body['location'] ?? $auth['city']));
        $categoryId  = (int) ($body['category_id'] ?? 0);
        $categorySlug = trim((string) ($body['category_slug'] ?? ''));

        if ($categoryId <= 0 && $categorySlug !== '') {
            $category = (new CategoryModel())->where('slug', $categorySlug)->first();
            if ($category !== null) {
                $categoryId = (int) $category['id'];
            }
        }

        if ($title === '' || $price <= 0 || $categoryId <= 0) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Judul, harga (> 0), dan kategori wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $tags = $body['tags'] ?? ['#revora'];
        if (is_array($tags)) {
            $tagsJson = (string) json_encode(array_values($tags));
        } else {
            $tagsJson = (string) json_encode([(string) $tags]);
        }

        $flags     = $body['flags'] ?? [];
        $flagsJson = is_array($flags)
            ? (string) json_encode(array_values($flags))
            : '[]';

        $productModel = new ProductModel();
        $productId    = (int) $productModel->insert([
            'user_id'        => (int) $auth['id'],
            'category_id'    => $categoryId,
            'title'          => $title,
            'description'    => trim((string) ($body['description'] ?? '')),
            'price'          => $price,
            'condition'      => $condition === '' ? 'Good' : $condition,
            'location'       => $location === '' ? 'Banjarmasin' : $location,
            'brand'          => trim((string) ($body['brand'] ?? '')),
            'model'          => trim((string) ($body['model'] ?? '')),
            'barcode'        => trim((string) ($body['barcode'] ?? '')) ?: null,
            'image_url'      => trim((string) ($body['image_url'] ?? 'assets/images/headphones.jpg')),
            'tags'           => $tagsJson,
            'flags'          => $flagsJson,
            'is_recommended' => 0,
            'is_latest'      => 1,
            'status'         => 'active',
        ]);

        $created = $this->baseProductQuery()->where('products.id', $productId)->first();

        return $this->respondSuccess(
            $this->formatProduct($created),
            null,
            ResponseInterface::HTTP_CREATED
        );
    }

    public function update(int $id): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productModel = new ProductModel();
        $existing     = $productModel->find($id);
        if ($existing === null) {
            return $this->respondError('NOT_FOUND', 'Produk tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }
        if ((int) $existing['user_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Anda bukan pemilik barang ini.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $body   = $this->jsonBody();
        $update = [];

        foreach (['title', 'description', 'condition', 'location', 'brand', 'model', 'image_url'] as $field) {
            if (array_key_exists($field, $body)) {
                $update[$field] = trim((string) $body[$field]);
            }
        }
        if (isset($body['price']) && (int) $body['price'] > 0) {
            $update['price'] = (int) $body['price'];
        }
        if (array_key_exists('flags', $body) && is_array($body['flags'])) {
            $update['flags'] = (string) json_encode(array_values($body['flags']));
        }
        if ($update !== []) {
            $productModel->update($id, $update);
        }

        $row = $this->baseProductQuery()->where('products.id', $id)->first();
        return $this->respondSuccess($this->formatProduct($row));
    }

    public function updateStatus(int $id): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productModel = new ProductModel();
        $existing     = $productModel->find($id);
        if ($existing === null) {
            return $this->respondError('NOT_FOUND', 'Produk tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }
        if ((int) $existing['user_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Anda bukan pemilik barang ini.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $status = trim((string) ($this->jsonBody()['status'] ?? ''));
        if (! in_array($status, ['active', 'sold', 'deleted'], true)) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Status harus active, sold, atau deleted.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $productModel->update($id, ['status' => $status]);
        $row = $this->baseProductQuery()->where('products.id', $id)->first();

        return $this->respondSuccess($this->formatProduct($row));
    }

    public function delete(int $id): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productModel = new ProductModel();
        $existing     = $productModel->find($id);
        if ($existing === null) {
            return $this->respondError('NOT_FOUND', 'Produk tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }
        if ((int) $existing['user_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Anda bukan pemilik barang ini.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $productModel->update($id, ['status' => 'deleted']);
        return $this->respondSuccess(['id' => $id, 'status' => 'deleted']);
    }

    public function uploadImage(int $id): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $productModel = new ProductModel();
        $existing     = $productModel->find($id);
        if ($existing === null) {
            return $this->respondError('NOT_FOUND', 'Produk tidak ditemukan.', ResponseInterface::HTTP_NOT_FOUND);
        }
        if ((int) $existing['user_id'] !== (int) $auth['id']) {
            return $this->respondError('FORBIDDEN', 'Anda bukan pemilik barang ini.', ResponseInterface::HTTP_FORBIDDEN);
        }

        $file = $this->request->getFile('image');
        if ($file === null || ! $file->isValid() || $file->hasMoved()) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'File foto tidak valid atau gagal diunggah.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $ext = strtolower($file->guessExtension() ?: $file->getClientExtension());
        if (! in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true)) {
            return $this->respondError(
                'UNSUPPORTED_MEDIA_TYPE',
                'Format foto harus jpg, jpeg, png, atau webp.',
                ResponseInterface::HTTP_UNSUPPORTED_MEDIA_TYPE
            );
        }

        if ($file->getSizeByUnit('kb') > 5120) {
            return $this->respondError(
                'PAYLOAD_TOO_LARGE',
                'Ukuran foto maksimal 5 MB.',
                ResponseInterface::HTTP_CONTENT_TOO_LARGE
            );
        }

        $targetDir = rtrim(FCPATH, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'uploads' . DIRECTORY_SEPARATOR . 'products';
        if (! is_dir($targetDir)) {
            mkdir($targetDir, 0775, true);
        }

        $newName = $file->getRandomName();
        $file->move($targetDir, $newName);

        $relativePath = 'uploads/products/' . $newName;
        $productModel->update($id, ['image_url' => $relativePath]);
        $row = $this->baseProductQuery()->where('products.id', $id)->first();

        return $this->respondSuccess($this->formatProduct($row));
    }

    private function baseProductQuery(): ProductModel
    {
        return (new ProductModel())
            ->select(
                'products.*, categories.name AS category_name, categories.slug AS category_slug, '
                . 'users.name AS seller_name, users.rating AS seller_rating, users.review_count AS seller_review_count'
            )
            ->join('categories', 'categories.id = products.category_id', 'left')
            ->join('users', 'users.id = products.user_id', 'left');
    }

    /**
     * @param array<string, mixed> $row
     * @return array<string, mixed>
     */
    private function formatProduct(array $row): array
    {
        $decodedTags  = json_decode((string) ($row['tags'] ?? '[]'), true);
        $decodedFlags = json_decode((string) ($row['flags'] ?? '[]'), true);
        $row['id']                  = (int) $row['id'];
        $row['user_id']             = $row['user_id'] !== null ? (int) $row['user_id'] : null;
        $row['category_id']         = (int) $row['category_id'];
        $row['price']               = (int) $row['price'];
        $row['is_recommended']      = (bool) $row['is_recommended'];
        $row['is_latest']           = (bool) $row['is_latest'];
        $row['seller_rating']       = (float) ($row['seller_rating'] ?? 4.9);
        $row['seller_review_count'] = (int) ($row['seller_review_count'] ?? 0);
        $row['tags']                = is_array($decodedTags) ? $decodedTags : [];
        $row['flags']               = is_array($decodedFlags) ? $decodedFlags : [];

        return $row;
    }
}
