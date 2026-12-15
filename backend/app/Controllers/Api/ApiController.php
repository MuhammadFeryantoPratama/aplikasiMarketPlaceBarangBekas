<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Libraries\TokenService;
use App\Models\UserModel;
use CodeIgniter\API\ResponseTrait;
use CodeIgniter\HTTP\ResponseInterface;
use Throwable;

/**
 * Base API controller enforcing the uniform JSON envelope and auth helpers.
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

    /**
     * @return array<string, mixed>
     */
    protected function jsonBody(): array
    {
        try {
            $json = $this->request->getJSON(true);
            if (is_array($json)) {
                return $json;
            }
        } catch (Throwable) {
            // Fall through to form/raw input.
        }

        $post = $this->request->getPost();
        return is_array($post) ? $post : [];
    }

    /**
     * @return array<string, mixed>|null
     */
    protected function currentUser(): ?array
    {
        $header = $this->request->getHeaderLine('Authorization');
        if (! preg_match('/^Bearer\s+(.+)$/i', $header, $matches)) {
            return null;
        }

        $claims = (new TokenService())->verifyToken($matches[1]);
        if ($claims === null) {
            return null;
        }

        $user = (new UserModel())->find($claims['sub']);
        return is_array($user) ? $user : null;
    }

    /**
     * @return array<string, mixed>|ResponseInterface
     */
    protected function requireAuth(): array|ResponseInterface
    {
        $user = $this->currentUser();
        if ($user === null) {
            return $this->respondError(
                'UNAUTHORIZED',
                'Silakan login terlebih dahulu atau token tidak valid.',
                ResponseInterface::HTTP_UNAUTHORIZED
            );
        }

        return $user;
    }

    /**
     * @param array<string, mixed> $user
     * @return array<string, mixed>
     */
    protected function sanitizeUser(array $user): array
    {
        return [
            'id'           => (int) $user['id'],
            'name'         => (string) $user['name'],
            'username'     => (string) $user['username'],
            'email'        => (string) $user['email'],
            'city'         => (string) $user['city'],
            'rating'       => (float) $user['rating'],
            'review_count' => (int) $user['review_count'],
        ];
    }
}
