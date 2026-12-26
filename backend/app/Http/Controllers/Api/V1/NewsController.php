<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NewsController extends Controller
{
    public function __construct(private readonly BpsApiService $bpsService)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $page = max(1, (int) $request->query('page', 1));
        $keyword = $request->query('keyword');
        $category = $request->query('category');

        $items = $this->bpsService->getNews(
            $page,
            is_string($keyword) ? $keyword : null,
            is_string($category) ? $category : null
        );

        return response()->json([
            'success' => true,
            'message' => 'Daftar berita berhasil diambil.',
            'data' => $items,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    public function show(string $id): JsonResponse
    {
        $item = $this->bpsService->getNewsDetail($id);
        if ($item === null) {
            return response()->json([
                'success' => false,
                'message' => 'Berita tidak ditemukan.',
                'data' => null,
                'meta' => [
                    'source' => $this->bpsService->dataSourceLabel(),
                    'domain' => $this->bpsService->domain(),
                ],
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail berita berhasil diambil.',
            'data' => $item,
            'meta' => [
                'source' => $this->bpsService->dataSourceLabel(),
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }
}
