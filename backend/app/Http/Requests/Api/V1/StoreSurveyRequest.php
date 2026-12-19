<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class StoreSurveyRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'respondent_name' => ['nullable', 'string', 'max:120'],
            'respondent_email' => ['nullable', 'email', 'max:120'],
            'service_used' => ['required', 'string', 'max:100'],
            'rating_overall' => ['required', 'integer', 'min:1', 'max:5'],
            'rating_data_quality' => ['required', 'integer', 'min:1', 'max:5'],
            'rating_service_speed' => ['required', 'integer', 'min:1', 'max:5'],
            'rating_ease_of_access' => ['required', 'integer', 'min:1', 'max:5'],
            'feedback' => ['nullable', 'string', 'max:2000'],
        ];
    }
}
