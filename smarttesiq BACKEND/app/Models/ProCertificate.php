<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ProCertificate extends Model
{
    protected $fillable = [
        'cert_code',
        'user_id',
        'participant_name',
        'iq_score',
        'iq_category',
        'total_correct',
        'total_questions',
        'module_scores',
        'tested_at',
        'edit_token_hash',
    ];

    protected $hidden = [
        'edit_token_hash',
    ];

    protected $casts = [
        'module_scores' => 'array',
        'tested_at' => 'datetime',
    ];
}
