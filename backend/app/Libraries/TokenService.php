<?php

namespace App\Libraries;

/**
 * Lightweight HMAC-SHA256 bearer token generator and verifier.
 */
class TokenService
{
    private const DEFAULT_TTL_SECONDS = 604800; // 7 days

    public function generateToken(int $userId, string $email): string
    {
        $payload = [
            'sub'   => $userId,
            'email' => $email,
            'iat'   => time(),
            'exp'   => time() + self::DEFAULT_TTL_SECONDS,
        ];

        $encodedPayload = $this->base64UrlEncode((string) json_encode($payload));
        $signature      = $this->sign($encodedPayload);

        return $encodedPayload . '.' . $signature;
    }

    /**
     * @return array{sub: int, email: string, iat: int, exp: int}|null
     */
    public function verifyToken(string $token): ?array
    {
        $parts = explode('.', trim($token));
        if (count($parts) !== 2) {
            return null;
        }

        [$encodedPayload, $signature] = $parts;
        $expectedSignature            = $this->sign($encodedPayload);

        if (! hash_equals($expectedSignature, $signature)) {
            return null;
        }

        $decoded = $this->base64UrlDecode($encodedPayload);
        $data    = json_decode($decoded, true);

        if (! is_array($data) || ! isset($data['sub'], $data['exp'])) {
            return null;
        }

        if ((int) $data['exp'] < time()) {
            return null;
        }

        return [
            'sub'   => (int) $data['sub'],
            'email' => (string) ($data['email'] ?? ''),
            'iat'   => (int) ($data['iat'] ?? 0),
            'exp'   => (int) $data['exp'],
        ];
    }

    private function sign(string $data): string
    {
        $secret = (string) (env('encryption.key') ?: 'revora-dev-secret-key-2026');

        return $this->base64UrlEncode(hash_hmac('sha256', $data, $secret, true));
    }

    private function base64UrlEncode(string $value): string
    {
        return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
    }

    private function base64UrlDecode(string $value): string
    {
        $remainder = strlen($value) % 4;
        if ($remainder !== 0) {
            $value .= str_repeat('=', 4 - $remainder);
        }

        return (string) base64_decode(strtr($value, '-_', '+/'));
    }
}
