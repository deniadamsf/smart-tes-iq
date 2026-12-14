<?php

namespace Tests\Unit;

use App\Http\Controllers\CertificateController;
use PHPUnit\Framework\TestCase;

class CertificateCodeFormatTest extends TestCase
{
    public function test_generated_certificate_code_matches_expected_format(): void
    {
        $code = CertificateController::generateCode();
        $this->assertMatchesRegularExpression(
            '/^STIQ-\d{6}-[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{5}$/',
            $code
        );
    }
}
