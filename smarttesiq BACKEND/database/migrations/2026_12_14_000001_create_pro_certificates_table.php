<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pro_certificates', function (Blueprint $table) {
            $table->id();
            $table->string('cert_code', 32)->unique();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('participant_name', 120);
            $table->unsignedSmallInteger('iq_score');
            $table->string('iq_category', 60);
            $table->unsignedSmallInteger('total_correct')->default(0);
            $table->unsignedSmallInteger('total_questions')->default(0);
            $table->json('module_scores')->nullable();
            $table->timestamp('tested_at');
            $table->string('edit_token_hash', 64)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pro_certificates');
    }
};
