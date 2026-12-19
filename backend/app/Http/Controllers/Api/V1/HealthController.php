<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;

class HealthController extends Controller
{
    public function __invoke(BpsApiService $bpsService): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => 'SiBanyuasin API berjalan normal.',
            'data' => [
                'status' => 'ok',
                'timestamp' => now()->toIso8601String(),
            ],
            'meta' => [
                'source' => $bpsService->dataSourceLabel(),
                'domain' => $bpsService->domain(),
            ],
        ]);
    }
}
