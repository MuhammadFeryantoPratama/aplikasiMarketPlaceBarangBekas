<?php

namespace App\Controllers\Api;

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
            $recommended  = $this->request->getGet('recommended');
            $latest       = $this->request->getGet('latest');

            $model = (new ProductModel())
                ->select('products.id, products.category_id, categories.name AS category_name, categories.slug AS category_slug, products.title, products.description, products.price, products.condition, products.location, products.brand, products.model, products.image_url, products.is_recommended, products.is_latest, products.status, products.created_at')
                ->join('categories', 'categories.id = products.category_id', 'left')
                ->where('products.status', 'active');

            if ($categorySlug !== '' && $categorySlug !== 'all') {
                $model->where('categories.slug', $categorySlug);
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
            $items = $model->orderBy('products.id', 'DESC')
                ->findAll($limit, ($page - 1) * $limit);

            return $this->respondSuccess($items, [
                'page'  => $page,
                'limit' => $limit,
                'total' => $total,
            ]);
        } catch (Throwable) {
            return $this->respondError(
                'DATABASE_ERROR',
                'Gagal memuat produk. Pastikan database sudah dijalankan dan dimigrasi.',
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }
    }

    public function show(int $id): ResponseInterface
    {
        try {
            $product = (new ProductModel())
                ->select('products.*, categories.name AS category_name, categories.slug AS category_slug')
                ->join('categories', 'categories.id = products.category_id', 'left')
                ->where('products.id', $id)
                ->first();

            if ($product === null) {
                return $this->respondError(
                    'NOT_FOUND',
                    'Produk tidak ditemukan.',
                    ResponseInterface::HTTP_NOT_FOUND
                );
            }

            return $this->respondSuccess($product);
        } catch (Throwable) {
            return $this->respondError(
                'DATABASE_ERROR',
                'Gagal memuat detail produk.',
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }
    }
}
