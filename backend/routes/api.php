<?php

use App\Http\Controllers\Api\V1\HealthController;
use App\Http\Controllers\Api\V1\IndicatorController;
use App\Http\Controllers\Api\V1\NewsController;
use App\Http\Controllers\Api\V1\PublicationController;
use App\Http\Controllers\Api\V1\ServiceRequestController;
use App\Http\Controllers\Api\V1\SurveyController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::get('/health', HealthController::class);

    Route::get('/news', [NewsController::class, 'index']);
    Route::get('/news/{id}', [NewsController::class, 'show']);

    Route::get('/indicators', [IndicatorController::class, 'indicators']);
    Route::get('/tables', [IndicatorController::class, 'tables']);
    Route::get('/tables/{id}', [IndicatorController::class, 'tableDetail']);

    Route::get('/publications', [PublicationController::class, 'index']);
    Route::get('/publications/{id}', [PublicationController::class, 'show']);

    Route::post('/service-requests', [ServiceRequestController::class, 'store'])
        ->middleware('throttle:service-request-submit');
    Route::get('/service-requests/{ticketCode}', [ServiceRequestController::class, 'show'])
        ->middleware('throttle:ticket-lookup');

    Route::post('/surveys', [SurveyController::class, 'store'])
        ->middleware('throttle:survey-submit');
    Route::get('/surveys/summary', [SurveyController::class, 'summary']);
});
