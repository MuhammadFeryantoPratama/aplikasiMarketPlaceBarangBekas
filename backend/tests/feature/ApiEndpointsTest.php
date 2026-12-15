<?php

namespace Tests\Feature;

use App\Libraries\TokenService;
use CodeIgniter\Test\CIUnitTestCase;
use CodeIgniter\Test\FeatureTestTrait;

class ApiEndpointsTest extends CIUnitTestCase
{
    use FeatureTestTrait;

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
}
