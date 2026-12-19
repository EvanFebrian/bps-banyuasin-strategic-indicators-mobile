<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreSurveyRequest;
use App\Models\SatisfactionSurvey;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;

class SurveyController extends Controller
{
    public function __construct(private readonly BpsApiService $bpsService)
    {
    }

    public function store(StoreSurveyRequest $request): JsonResponse
    {
        $survey = SatisfactionSurvey::create($request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Terima kasih, survei kepuasan Anda telah tersimpan.',
            'data' => $survey,
            'meta' => [
                'source' => 'database',
                'domain' => $this->bpsService->domain(),
            ],
        ], 201);
    }

    public function summary(): JsonResponse
    {
        $total = SatisfactionSurvey::query()->count();

        $summary = [
            'total_responses' => $total,
            'avg_overall' => $total > 0 ? round((float) SatisfactionSurvey::query()->avg('rating_overall'), 2) : 0.0,
            'avg_data_quality' => $total > 0 ? round((float) SatisfactionSurvey::query()->avg('rating_data_quality'), 2) : 0.0,
            'avg_service_speed' => $total > 0 ? round((float) SatisfactionSurvey::query()->avg('rating_service_speed'), 2) : 0.0,
            'avg_ease_of_access' => $total > 0 ? round((float) SatisfactionSurvey::query()->avg('rating_ease_of_access'), 2) : 0.0,
        ];

        return response()->json([
            'success' => true,
            'message' => 'Ringkasan survei kepuasan berhasil diambil.',
            'data' => $summary,
            'meta' => [
                'source' => 'database',
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }
}
