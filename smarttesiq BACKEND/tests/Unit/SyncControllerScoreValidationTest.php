<?php

namespace Tests\Unit;

use App\Http\Controllers\SyncController;
use PHPUnit\Framework\TestCase;
use ReflectionMethod;

class SyncControllerScoreValidationTest extends TestCase
{
    private function isScoreValid(string $name, int $score, int $total): bool
    {
        $controller = new SyncController();
        $method = new ReflectionMethod(SyncController::class, 'skorTesValid');
        $method->setAccessible(true);

        return (bool) $method->invoke($controller, $name, $score, $total);
    }

    public function test_iq_pro_scores_above_total_questions_are_accepted(): void
    {
        $this->assertTrue($this->isScoreValid('Tes IQ Komprehensif (PRO)', 135, 114));
        $this->assertTrue($this->isScoreValid('Tes IQ Komprehensif (PRO)', 70, 114));
        $this->assertFalse($this->isScoreValid('Tes IQ Komprehensif (PRO)', 20, 114));
        $this->assertFalse($this->isScoreValid('Tes IQ Komprehensif (PRO)', 250, 114));
    }

    public function test_cognitive_free_and_pro_subtests_enforce_score_not_exceeding_total(): void
    {
        $this->assertTrue($this->isScoreValid('Analogi Verbal', 25, 30));
        $this->assertFalse($this->isScoreValid('Analogi Verbal', 31, 30));

        $this->assertTrue($this->isScoreValid('Deret Angka (PRO)', 25, 25));
        $this->assertFalse($this->isScoreValid('Deret Angka (PRO)', 26, 25));
    }

    public function test_projective_personality_and_likert_tests_are_accepted_within_bounds(): void
    {
        $this->assertTrue($this->isScoreValid('Tes Wartegg (AI)', 100, 8));
        $this->assertTrue($this->isScoreValid('Tes 16 Kepribadian (MBTI)', 100, 40));
        $this->assertTrue($this->isScoreValid('Tes EQ (AI)', 160, 43));
        $this->assertTrue($this->isScoreValid('Tes SQ (AI)', 190, 50));
        $this->assertFalse($this->isScoreValid('Tes EQ (AI)', 999, 43));
    }
}
