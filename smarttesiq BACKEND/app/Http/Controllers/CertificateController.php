<?php

namespace App\Http\Controllers;

use App\Models\ProCertificate;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CertificateController extends Controller
{
    private const APP_SECRET_DEFAULT = 'CLARA_RAHASIA_123_SUPER_AMAN';
    private const CODE_ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

    public static function generateCode(): string
    {
        $alphabet = self::CODE_ALPHABET;
        $maxIndex = strlen($alphabet) - 1;
        $suffix = '';
        for ($i = 0; $i < 5; $i++) {
            $suffix .= $alphabet[random_int(0, $maxIndex)];
        }

        return 'STIQ-' . date('ymd') . '-' . $suffix;
    }

    public function issue(Request $request)
    {
        $expectedSecret = (string) env('GEMINI_APP_SECRET', self::APP_SECRET_DEFAULT);
        $providedSecret = (string) $request->header('X-App-Secret', '');
        if ($expectedSecret === '' || ! hash_equals($expectedSecret, $providedSecret)) {
            return response()->json(['error' => 'Unauthorized application request.'], 401);
        }

        $validator = Validator::make($request->all(), [
            'participant_name' => 'required|string|max:120',
            'iq_score' => 'required|integer|min:40|max:200',
            'iq_category' => 'required|string|max:60',
            'total_correct' => 'nullable|integer|min:0|max:200',
            'total_questions' => 'nullable|integer|min:0|max:200',
            'module_scores' => 'nullable|array|max:5',
            'module_scores.*.name' => 'required_with:module_scores|string|max:80',
            'module_scores.*.score' => 'required_with:module_scores|integer|min:0|max:100',
            'module_scores.*.total' => 'required_with:module_scores|integer|min:0|max:100',
            'tested_at' => 'nullable|date',
            'cert_code' => 'nullable|string|max:32',
            'edit_token' => 'nullable|string|max:64',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => 'Payload sertifikat tidak valid.',
                'details' => $validator->errors(),
            ], 422);
        }

        $data = $validator->validated();
        $participantName = trim($data['participant_name']);
        if ($participantName === '') {
            return response()->json(['error' => 'Nama peserta wajib diisi.'], 422);
        }

        $existingCode = isset($data['cert_code']) ? strtoupper(trim((string) $data['cert_code'])) : '';
        $editToken = isset($data['edit_token']) ? trim((string) $data['edit_token']) : '';

        if ($existingCode !== '' && $editToken !== '') {
            $existing = ProCertificate::where('cert_code', $existingCode)->first();
            if (
                $existing !== null &&
                $existing->edit_token_hash !== null &&
                hash_equals($existing->edit_token_hash, hash('sha256', $editToken))
            ) {
                $existing->participant_name = $participantName;
                if (empty($existing->module_scores) && ! empty($data['module_scores'])) {
                    $existing->module_scores = $data['module_scores'];
                }
                if ($existing->total_correct === 0 && ! empty($data['total_correct'])) {
                    $existing->total_correct = (int) $data['total_correct'];
                }
                if ($existing->total_questions === 0 && ! empty($data['total_questions'])) {
                    $existing->total_questions = (int) $data['total_questions'];
                }
                $existing->save();

                return response()->json([
                    'status' => 'ok',
                    'cert_code' => $existing->cert_code,
                    'edit_token' => $editToken,
                    'verify_url' => 'https://smarttesiq.cellanoma.my.id/verify/' . $existing->cert_code,
                ], 200);
            }
        }

        $certCode = self::generateCode();
        $attempts = 0;
        while (ProCertificate::where('cert_code', $certCode)->exists() && $attempts < 8) {
            $certCode = self::generateCode();
            $attempts++;
        }

        $newEditToken = bin2hex(random_bytes(16));
        $userId = $request->user('sanctum')?->id;
        $testedAt = isset($data['tested_at'])
            ? Carbon::parse($data['tested_at'])
            : now();

        $certificate = ProCertificate::create([
            'cert_code' => $certCode,
            'user_id' => $userId,
            'participant_name' => $participantName,
            'iq_score' => (int) $data['iq_score'],
            'iq_category' => trim($data['iq_category']),
            'total_correct' => (int) ($data['total_correct'] ?? 0),
            'total_questions' => (int) ($data['total_questions'] ?? 0),
            'module_scores' => $data['module_scores'] ?? null,
            'tested_at' => $testedAt,
            'edit_token_hash' => hash('sha256', $newEditToken),
        ]);

        return response()->json([
            'status' => 'ok',
            'cert_code' => $certificate->cert_code,
            'edit_token' => $newEditToken,
            'verify_url' => 'https://smarttesiq.cellanoma.my.id/verify/' . $certificate->cert_code,
        ], 201);
    }

    public function verify(Request $request, ?string $code = null)
    {
        $rawCode = $code ?? (string) $request->query('code', '');
        $normalized = strtoupper(trim($rawCode));
        $certificate = null;

        if ($normalized !== '') {
            $certificate = ProCertificate::where('cert_code', $normalized)->first();
        }

        return response()->view('verify_certificate', [
            'queryCode' => $normalized,
            'certificate' => $certificate,
            'checkedAt' => now(),
        ]);
    }
}
