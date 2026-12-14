<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use CodeIgniter\API\ResponseTrait;
use CodeIgniter\HTTP\ResponseInterface;

/**
 * Base API controller enforcing the uniform JSON envelope defined in the PRD.
 */
abstract class ApiController extends BaseController
{
    use ResponseTrait;

    protected function respondSuccess(
        mixed $data,
        ?array $meta = null,
        int $status = ResponseInterface::HTTP_OK
    ): ResponseInterface {
        $payload = [
            'success' => true,
            'data'    => $data,
        ];

        if ($meta !== null) {
            $payload['meta'] = $meta;
        }

        return $this->respond($payload, $status);
    }

    protected function respondError(
        string $code,
        string $message,
        int $status = ResponseInterface::HTTP_BAD_REQUEST,
        array $details = []
    ): ResponseInterface {
        $error = [
            'code'    => $code,
            'message' => $message,
        ];

        if ($details !== []) {
            $error['details'] = $details;
        }

        return $this->respond([
            'success' => false,
            'error'   => $error,
        ], $status);
    }
}
