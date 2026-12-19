<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SatisfactionSurvey extends Model
{
    protected $fillable = [
        'respondent_name',
        'respondent_email',
        'service_used',
        'rating_overall',
        'rating_data_quality',
        'rating_service_speed',
        'rating_ease_of_access',
        'feedback',
    ];

    protected function casts(): array
    {
        return [
            'rating_overall' => 'integer',
            'rating_data_quality' => 'integer',
            'rating_service_speed' => 'integer',
            'rating_ease_of_access' => 'integer',
        ];
    }
}
