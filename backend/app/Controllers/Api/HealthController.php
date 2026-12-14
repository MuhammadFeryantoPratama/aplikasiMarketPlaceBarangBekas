<?php

namespace App\Controllers\Api;

use CodeIgniter\HTTP\ResponseInterface;
use Config\Database;
use Throwable;

class HealthController extends ApiController
{
    public function index(): ResponseInterface
    {
        $dbStatus = 'disconnected';

        try {
            $db = Database::connect();
            $db->initialize();
            $dbStatus = 'connected';
        } catch (Throwable) {
            $dbStatus = 'disconnected';
        }

        return $this->respondSuccess([
            'app'       => 'Revora REST API',
            'framework' => 'CodeIgniter 4',
            'status'    => 'ok',
            'database'  => $dbStatus,
            'timestamp' => date(DATE_ATOM),
        ]);
    }
}
