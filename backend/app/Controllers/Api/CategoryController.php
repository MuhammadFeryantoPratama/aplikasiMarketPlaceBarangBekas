<?php

namespace App\Controllers\Api;

use App\Models\CategoryModel;
use CodeIgniter\HTTP\ResponseInterface;
use Throwable;

class CategoryController extends ApiController
{
    public function index(): ResponseInterface
    {
        try {
            $categories = (new CategoryModel())
                ->select('id, name, slug, icon')
                ->orderBy('id', 'ASC')
                ->findAll();

            return $this->respondSuccess($categories);
        } catch (Throwable $e) {
            return $this->respondError(
                'DATABASE_ERROR',
                'Gagal memuat kategori. Pastikan database sudah dijalankan dan dimigrasi.',
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }
    }
}
