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
            'data' => $this->toPublicPayload($record),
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
            'data' => $this->toPublicPayload($record),
            'meta' => [
                'source' => 'database',
                'domain' => $this->bpsService->domain(),
            ],
        ]);
    }

    /**
     * @return array{ticket_code: string, type: string, status: string, preferred_date: ?string}
     */
    private function toPublicPayload(ServiceRequest $record): array
    {
        return [
            'ticket_code' => $record->ticket_code,
            'type' => $record->type,
            'status' => $record->status,
            'preferred_date' => $record->preferred_date?->format('Y-m-d'),
        ];
    }

    private function generateUniqueTicketCode(): string
    {
        $domain = $this->bpsService->domain();
        $date = now()->format('Ymd');

        do {
            $suffix = strtoupper(Str::random(10));
            $code = "BPS-{$domain}-{$date}-{$suffix}";
        } while (ServiceRequest::query()->where('ticket_code', $code)->exists());

        return $code;
    }
}
