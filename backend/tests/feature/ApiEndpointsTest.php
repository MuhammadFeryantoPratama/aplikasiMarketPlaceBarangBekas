<?php

namespace Tests\Feature;

use App\Libraries\TokenService;
use App\Models\MlScanResultModel;
use App\Models\OrderModel;
use App\Models\ProductCatalogModel;
use App\Models\ReportModel;
use App\Models\ReviewModel;
use App\Models\UserModel;
use CodeIgniter\Test\CIUnitTestCase;
use CodeIgniter\Test\FeatureTestTrait;

class ApiEndpointsTest extends CIUnitTestCase
{
    use FeatureTestTrait;

    protected function setUp(): void
    {
        parent::setUp();

        /** @var \Config\Database $dbConfig */
        $dbConfig        = config('Database');
        $dbConfig->tests = [
            'DSN'          => '',
            'hostname'     => '127.0.0.1',
            'username'     => 'root',
            'password'     => '',
            'database'     => 'revora_db',
            'DBDriver'     => 'MySQLi',
            'DBPrefix'     => '',
            'pConnect'     => false,
            'DBDebug'      => true,
            'charset'      => 'utf8mb4',
            'DBCollat'     => 'utf8mb4_general_ci',
            'swapPre'      => '',
            'encrypt'      => false,
            'compress'     => false,
            'strictOn'     => false,
            'failover'     => [],
            'port'         => 3306,
            'numberNative' => false,
            'foundRows'    => false,
            'dateFormat'   => [
                'date'     => 'Y-m-d',
                'datetime' => 'Y-m-d H:i:s',
                'time'     => 'H:i:s',
            ],
        ];
    }

    private function authHeadersForFeryanto(): array
    {
        $user = (new UserModel())->where('email', 'feryanto@revora.id')->first();
        $this->assertNotNull($user);
        $token = (new TokenService())->generateToken((int) $user['id'], (string) $user['email']);

        return ['Authorization' => 'Bearer ' . $token];
    }

    public function testHealthEndpointReturnsSuccessEnvelope(): void
    {
        $result = $this->get('/api/health');

        $result->assertStatus(200);
        $result->assertJSONFragment([
            'success' => true,
            'data'    => [
                'app'       => 'Revora REST API',
                'framework' => 'CodeIgniter 4',
                'status'    => 'ok',
            ],
        ]);
    }

    public function testCorsPreflightReturnsNoContentWithHeaders(): void
    {
        $result = $this->withHeaders([
            'Origin'                         => 'http://localhost:5000',
            'Access-Control-Request-Method'  => 'GET',
            'Access-Control-Request-Headers' => 'Authorization, Content-Type',
        ])->call('options', '/api/products');

        $result->assertStatus(204);
        $result->assertHeader('Access-Control-Allow-Origin', '*');
    }

    public function testTokenServiceSignsAndVerifiesClaims(): void
    {
        $service = new TokenService();
        $token   = $service->generateToken(7, 'user@revora.id');
        $claims  = $service->verifyToken($token);

        $this->assertNotNull($claims);
        $this->assertSame(7, $claims['sub']);
        $this->assertSame('user@revora.id', $claims['email']);
        $this->assertNull($service->verifyToken($token . 'tampered'));
    }

    public function testMlLabelMappingsAndBarcodeLookupWork(): void
    {
        $mappingsResult = $this->get('/api/ml/label-mappings');
        $mappingsResult->assertStatus(200);
        $mappingsPayload = json_decode($mappingsResult->getJSON(), true);
        $this->assertTrue($mappingsPayload['success']);
        $this->assertNotEmpty($mappingsPayload['data']);

        $barcodeResult = $this->get('/api/catalog/barcode/4548736112162');
        $barcodeResult->assertStatus(200);
        $barcodePayload = json_decode($barcodeResult->getJSON(), true);
        $this->assertTrue($barcodePayload['success']);
        $this->assertSame('Sony', $barcodePayload['data']['brand']);
        $this->assertTrue($barcodePayload['data']['duplicate_warning']);
    }

    public function testPriceSuggestionsEndpointReturnsPercentiles(): void
    {
        $result = $this->get('/api/price-suggestions?category_slug=elektronik');
        $result->assertStatus(200);

        $payload = json_decode($result->getJSON(), true);
        $this->assertTrue($payload['success']);
        $this->assertArrayHasKey('median_price', $payload['data']);
        $this->assertArrayHasKey('p25_price', $payload['data']);
        $this->assertArrayHasKey('p75_price', $payload['data']);
        $this->assertGreaterThan(0, $payload['data']['median_price']);
    }

    public function testMlScanResultLifecycleAndFeedback(): void
    {
        $headers   = $this->authHeadersForFeryanto();
        $createdId = null;

        try {
            $createResult = $this->withHeaders($headers)
                ->withBodyFormat('json')
                ->post('/api/ml/scan-results', [
                    'feature_type'     => 'IMAGE_LABEL',
                    'summary'          => 'Headphones · Elektronik (91%)',
                    'confidence'       => 0.91,
                    'tags'             => ['#elektronik', '#headphone'],
                    'raw_result'       => ['labels' => [['label' => 'Headphones', 'confidence' => 0.91]]],
                    'processed_result' => ['category_slug' => 'elektronik', 'accepted_primary' => true],
                    'accepted'         => true,
                ]);
            $createResult->assertStatus(201);
            $createPayload = json_decode($createResult->getJSON(), true);
            $createdId     = (int) $createPayload['data']['id'];

            $feedbackResult = $this->withHeaders($headers)
                ->withBodyFormat('json')
                ->patch('/api/ml/scan-results/' . $createdId, [
                    'accepted'              => false,
                    'corrected_category_id' => 2,
                ]);
            $feedbackResult->assertStatus(200);
            $feedbackPayload = json_decode($feedbackResult->getJSON(), true);
            $this->assertFalse($feedbackPayload['data']['accepted']);
            $this->assertSame(2, $feedbackPayload['data']['corrected_category_id']);
        } finally {
            if ($createdId !== null) {
                (new MlScanResultModel())->delete($createdId);
            }
        }
    }

    public function testCreateCatalogReportAndReviewEndpoints(): void
    {
        $headers       = $this->authHeadersForFeryanto();
        $catalogId     = null;
        $reportId      = null;
        $orderId       = null;
        $reviewId      = null;
        $testBarcode   = '8999999000123';
        $seller        = (new UserModel())->where('email', 'ucup@revora.id')->first();
        $this->assertNotNull($seller);
        $origRating    = $seller['rating'];
        $origCount     = $seller['review_count'];

        try {
            // 1. Catalog contribution
            $catRes = $this->withHeaders($headers)
                ->withBodyFormat('json')
                ->post('/api/catalog', [
                    'barcode'       => $testBarcode,
                    'brand'         => 'Logitech',
                    'name'          => 'Logitech MX Master 3S',
                    'category_slug' => 'elektronik',
                    'specs'         => 'Mouse wireless 8000 DPI USB-C',
                ]);
            $catRes->assertStatus(201);
            $catalogId = (int) json_decode($catRes->getJSON(), true)['data']['id'];

            // 2. Moderation report
            $repRes = $this->withHeaders($headers)
                ->withBodyFormat('json')
                ->post('/api/reports', [
                    'product_id'  => 1,
                    'reason'      => 'Foto mengandung nomor kontak pribadi',
                    'description' => 'Terdeteksi via pengujian API',
                ]);
            $repRes->assertStatus(201);
            $reportId = (int) json_decode($repRes->getJSON(), true)['data']['id'];

            // 3. Order review (create temp completed order, review, read user reviews)
            $buyer = (new UserModel())->where('email', 'feryanto@revora.id')->first();
            $orderId = (int) (new OrderModel())->insert([
                'buyer_id'        => (int) $buyer['id'],
                'seller_id'       => (int) $seller['id'],
                'product_id'      => 1,
                'price'           => 2150000,
                'delivery_method' => 'COD (Ketemu Langsung)',
                'status'          => 'completed',
                'handover_token'  => 'REV-COD-9999',
            ]);

            $revRes = $this->withHeaders($headers)
                ->withBodyFormat('json')
                ->post('/api/orders/' . $orderId . '/review', [
                    'rating'  => 5,
                    'comment' => 'Barang sesuai deskripsi dan transaksi COD cepat.',
                ]);
            $revRes->assertStatus(201);
            $revPayload = json_decode($revRes->getJSON(), true);
            $reviewId   = (int) $revPayload['data']['review']['id'];

            $listRev = $this->get('/api/users/' . (int) $seller['id'] . '/reviews');
            $listRev->assertStatus(200);
            $listPayload = json_decode($listRev->getJSON(), true);
            $this->assertGreaterThanOrEqual(1, $listPayload['meta']['review_count']);
        } finally {
            if ($reviewId !== null) {
                (new ReviewModel())->delete($reviewId);
            }
            if ($orderId !== null) {
                (new OrderModel())->delete($orderId);
            }
            if ($reportId !== null) {
                (new ReportModel())->delete($reportId);
            }
            if ($catalogId !== null) {
                (new ProductCatalogModel())->delete($catalogId);
            }
            (new UserModel())->update((int) $seller['id'], [
                'rating'       => $origRating,
                'review_count' => $origCount,
            ]);
        }
    }
}
