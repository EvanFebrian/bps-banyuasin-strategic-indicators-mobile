<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PublicationController extends Controller
{
    public function __construct(private readonly BpsApiService $bpsService)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $page = max(1, (int) $request->query('page', 1));
        $keyword = $request->query('keyword');

        $items = $this->bpsService->getPublications(
            $page,
            is_string($keyword) ? $keyword : null
        );

        return response()->json([
            'success' => true,
            'message' => 'Daftar publikasi statistik berhasil diambil.',
            'data' => $items,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    public function show(string $id): JsonResponse
    {
        $item = $this->bpsService->getPublicationDetail($id);
        if ($item === null) {
            return response()->json([
                'success' => false,
                'message' => 'Publikasi tidak ditemukan.',
                'data' => null,
                'meta' => [
                    'source' => $this->bpsService->dataSourceLabel(),
                    'domain' => $this->bpsService->domain(),
                ],
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail publikasi berhasil diambil.',
            'data' => $item,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }
}
