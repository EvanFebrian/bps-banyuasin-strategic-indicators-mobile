<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        RateLimiter::for('ticket-lookup', function (Request $request): Limit {
            return Limit::perMinute(10)
                ->by($request->ip())
                ->response(fn () => response()->json([
                    'success' => false,
                    'message' => 'Terlalu banyak percobaan pengecekan tiket. Silakan tunggu satu menit.',
                    'data' => null,
                ], 429));
        });

        RateLimiter::for('service-request-submit', function (Request $request): Limit {
            return Limit::perMinute(5)
                ->by($request->ip())
                ->response(fn () => response()->json([
                    'success' => false,
                    'message' => 'Terlalu banyak pengiriman permohonan. Silakan coba lagi beberapa saat.',
                    'data' => null,
                ], 429));
        });

        RateLimiter::for('survey-submit', function (Request $request): Limit {
            return Limit::perMinute(5)
                ->by($request->ip())
                ->response(fn () => response()->json([
                    'success' => false,
                    'message' => 'Terlalu banyak pengiriman survei. Silakan coba lagi beberapa saat.',
                    'data' => null,
                ], 429));
        });
    }
}
