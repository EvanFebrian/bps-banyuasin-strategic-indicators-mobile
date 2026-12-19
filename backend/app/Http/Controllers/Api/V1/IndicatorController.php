<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class IndicatorController extends Controller
{
    public function __construct(private readonly BpsApiService $bpsService)
    {
    }

    public function indicators(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => 'Daftar indikator strategis berhasil diambil.',
            'data' => $this->bpsService->getIndicators(),
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    public function tables(Request $request): JsonResponse
    {
        $category = $request->query('category');
        $keyword = $request->query('keyword');

        $tables = $this->bpsService->getTables(
            is_string($category) ? $category : null,
            is_string($keyword) ? $keyword : null
        );

        return response()->json([
            'success' => true,
            'message' => 'Daftar tabel indikator berhasil diambil.',
            'data' => $tables,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    public function tableDetail(string $id): JsonResponse
    {
        $table = $this->bpsService->getTableDetail($id);
        if ($table === null) {
            return response()->json([
                'success' => false,
                'message' => 'Tabel statistik tidak ditemukan.',
                'data' => null,
                'meta' => [
                    'source' => $this->bpsService->dataSourceLabel(),
                    'domain' => $this->bpsService->domain(),
                ],
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail tabel statistik berhasil diambil.',
            'data' => $table,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }
}
