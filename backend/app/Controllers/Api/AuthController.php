<?php

namespace App\Controllers\Api;

use App\Libraries\TokenService;
use App\Models\UserModel;
use CodeIgniter\HTTP\ResponseInterface;

class AuthController extends ApiController
{
    public function register(): ResponseInterface
    {
        $body     = $this->jsonBody();
        $name     = trim((string) ($body['name'] ?? ''));
        $email    = strtolower(trim((string) ($body['email'] ?? '')));
        $password = (string) ($body['password'] ?? '');
        $city     = trim((string) ($body['city'] ?? 'Banjarmasin'));

        $errors = [];
        if ($name === '') {
            $errors[] = ['field' => 'name', 'message' => 'Nama lengkap wajib diisi'];
        }
        if (! filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $errors[] = ['field' => 'email', 'message' => 'Format email tidak valid'];
        }
        if (strlen($password) < 8) {
            $errors[] = ['field' => 'password', 'message' => 'Kata sandi minimal 8 karakter'];
        }

        if ($errors !== []) {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Data registrasi tidak valid.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY,
                $errors
            );
        }

        $userModel = new UserModel();
        if ($userModel->where('email', $email)->first() !== null) {
            return $this->respondError(
                'EMAIL_EXISTS',
                'Email sudah terdaftar.',
                ResponseInterface::HTTP_CONFLICT
            );
        }

        $baseUsername = preg_replace('/[^a-z0-9_]/', '', strtolower(explode('@', $email)[0])) ?: 'user';
        $username     = $baseUsername;
        $suffix       = 1;
        while ($userModel->where('username', $username)->first() !== null) {
            $username = $baseUsername . $suffix;
            $suffix++;
        }

        $userId = (int) $userModel->insert([
            'name'          => $name,
            'username'      => $username,
            'email'         => $email,
            'password_hash' => password_hash($password, PASSWORD_BCRYPT),
            'city'          => $city === '' ? 'Banjarmasin' : $city,
            'rating'        => 5.00,
            'review_count'  => 0,
        ]);

        $user  = $userModel->find($userId);
        $token = (new TokenService())->generateToken($userId, $email);

        return $this->respondSuccess([
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $this->sanitizeUser($user),
        ], null, ResponseInterface::HTTP_CREATED);
    }

    public function login(): ResponseInterface
    {
        $body     = $this->jsonBody();
        $email    = strtolower(trim((string) ($body['email'] ?? '')));
        $password = (string) ($body['password'] ?? '');

        if (! filter_var($email, FILTER_VALIDATE_EMAIL) || $password === '') {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Email dan kata sandi wajib diisi.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $user = (new UserModel())->where('email', $email)->first();
        if ($user === null || ! password_verify($password, (string) $user['password_hash'])) {
            return $this->respondError(
                'INVALID_CREDENTIALS',
                'Email atau kata sandi salah.',
                ResponseInterface::HTTP_UNAUTHORIZED
            );
        }

        $token = (new TokenService())->generateToken((int) $user['id'], $email);

        return $this->respondSuccess([
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $this->sanitizeUser($user),
        ]);
    }

    public function me(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        return $this->respondSuccess($this->sanitizeUser($auth));
    }

    public function updateProfile(): ResponseInterface
    {
        $auth = $this->requireAuth();
        if ($auth instanceof ResponseInterface) {
            return $auth;
        }

        $body     = $this->jsonBody();
        $name     = trim((string) ($body['name'] ?? $auth['name']));
        $username = strtolower(ltrim(trim((string) ($body['username'] ?? $auth['username'])), '@'));
        $city     = trim((string) ($body['city'] ?? $auth['city']));

        if ($name === '' || $username === '') {
            return $this->respondError(
                'VALIDATION_ERROR',
                'Nama dan username tidak boleh kosong.',
                ResponseInterface::HTTP_UNPROCESSABLE_ENTITY
            );
        }

        $userModel = new UserModel();
        $conflict  = $userModel->where('username', $username)
            ->where('id !=', (int) $auth['id'])
            ->first();

        if ($conflict !== null) {
            return $this->respondError(
                'USERNAME_EXISTS',
                'Username sudah digunakan pengguna lain.',
                ResponseInterface::HTTP_CONFLICT
            );
        }

        $userModel->update((int) $auth['id'], [
            'name'     => $name,
            'username' => $username,
            'city'     => $city === '' ? 'Banjarmasin' : $city,
        ]);

        $updated = $userModel->find((int) $auth['id']);

        return $this->respondSuccess($this->sanitizeUser($updated));
    }
}
