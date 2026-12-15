<?php

namespace App\Controllers\Api;

use App\Models\CategoryModel;
use App\Models\ProductModel;
use CodeIgniter\HTTP\ResponseInterface;

class PriceSuggestionController extends ApiController
{
    public function index(): ResponseInterface
    {
        $categoryId   = (int) ($this->request->getGet('category_id') ?? 0);
        $categorySlug = trim((string) ($this->request->getGet('category_slug') ?? ''));
        $brand        = trim((string) ($this->request->getGet('brand') ?? ''));
        $condition    = trim((string) ($this->request->getGet('condition') ?? ''));

        if ($categoryId <= 0 && $categorySlug !== '') {
            $category = (new CategoryModel())->where('slug', $categorySlug)->first();
            if ($category !== null) {
                $categoryId = (int) $category['id'];
            }
        }

        $query = (new ProductModel())
            ->select('price')
            ->whereIn('status', ['active', 'sold']);

        if ($categoryId > 0) {
            $query->where('category_id', $categoryId);
        }
        if ($condition !== '' && $condition !== 'Semua') {
            $query->where('condition', $condition);
        }
        if ($brand !== '') {
            $query->like('brand', $brand);
        }

        $rows = $query->orderBy('price', 'ASC')->findAll();

        // Widen to category-wide active/sold listings if narrower filter has < 5 samples
        if (count($rows) < 5 && $categoryId > 0) {
            $rows = (new ProductModel())
                ->select('price')
                ->whereIn('status', ['active', 'sold'])
                ->where('category_id', $categoryId)
                ->orderBy('price', 'ASC')
                ->findAll();
        }

        $prices = array_values(array_map(static fn (array $r): int => (int) $r['price'], $rows));
        $count  = count($prices);

        if ($count === 0) {
            return $this->respondSuccess([
                'sample_count'       => 0,
                'has_enough_samples' => false,
                'min_price'          => 150000,
                'p25_price'          => 250000,
                'median_price'       => 450000,
                'p75_price'          => 750000,
                'max_price'          => 1200000,
                'note'               => 'Belum ada pembanding cukup di kategori ini; rentang menggunakan estimasi dasar.',
            ]);
        }

        $p25    = $this->percentile($prices, 0.25);
        $median = $this->percentile($prices, 0.50);
        $p75    = $this->percentile($prices, 0.75);

        return $this->respondSuccess([
            'sample_count'       => $count,
            'has_enough_samples' => $count >= 5,
            'min_price'          => $prices[0],
            'p25_price'          => $p25,
            'median_price'       => $median,
            'p75_price'          => $p75,
            'max_price'          => $prices[$count - 1],
            'note'               => $count >= 5
                ? "Berdasarkan $count listing pembanding di pasar Revora."
                : "Baru tersedia $count listing pembanding (minimum ideal 5 listing).",
        ]);
    }

    /**
     * @param list<int> $sorted
     */
    private function percentile(array $sorted, float $p): int
    {
        $n = count($sorted);
        if ($n === 1) {
            return $sorted[0];
        }
        $idx  = $p * ($n - 1);
        $low  = (int) floor($idx);
        $high = (int) ceil($idx);
        if ($low === $high) {
            return $sorted[$low];
        }
        $fraction = $idx - $low;
        return (int) round($sorted[$low] + ($sorted[$high] - $sorted[$low]) * $fraction);
    }
}
