<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreServiceRequestRequest;
use App\Models\ServiceRequest;
use App\Services\BpsApiService;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Str;

class ServiceRequestController extends Controller
{
    public function __construct(private readonly BpsApiService $bpsService)
    {
    }

    public function store(StoreServiceRequestRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $ticketCode = $this->generateUniqueTicketCode();

        $record = ServiceRequest::create([
            ...$validated,
            'ticket_code' => $ticketCode,
            'status' => 'pending',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Permohonan berhasil dikirim.',
            'data' => $record,
            'meta' => [
                'source' => 'database',
                'domain' => $this->bpsService->domain(),
            ],
        ], 201);
    }

    public function show(string $ticketCode): JsonResponse
    {
        $record = ServiceRequest::query()
            ->where('ticket_code', strtoupper(trim($ticketCode)))
            ->first();

        if ($record === null) {
            return response()->json([
                'success' => false,
                'message' => 'Nomor tiket tidak ditemukan.',
                'data' => null,
                'meta' => [
                    'source' => 'database',
                    'domain' => $this->bpsService->domain(),
                ],
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status tiket ditemukan.',
            'data' => $record,
            'meta' => [
                'source' => 'database',
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    private function generateUniqueTicketCode(): string
    {
        $domain = $this->bpsService->domain();
        $date = now()->format('Ymd');

        do {
            $suffix = strtoupper(Str::random(4));
            $code = "BPS-{$domain}-{$date}-{$suffix}";
        } while (ServiceRequest::query()->where('ticket_code', $code)->exists());

        return $code;
    }
}
