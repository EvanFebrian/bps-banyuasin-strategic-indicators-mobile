<?php

namespace Tests\Feature\Api\V1;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BpsApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_health_endpoint_returns_ok(): void
    {
        $response = $this->getJson('/api/v1/health');

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', 'ok')
            ->assertJsonPath('meta.domain', '1607');
    }

    public function test_indicators_and_tables_endpoints_work(): void
    {
        $this->getJson('/api/v1/indicators')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(6, 'data');

        $this->getJson('/api/v1/tables?category=Kependudukan')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data');

        $detailPenduduk = $this->getJson('/api/v1/tables/penduduk-kecamatan')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.id', 'penduduk-kecamatan')
            ->assertJsonCount(3, 'data.interpretation.key_insights');

        $this->assertNotEmpty($detailPenduduk->json('data.interpretation.definition'));
        $this->assertNotEmpty($detailPenduduk->json('data.interpretation.how_to_read'));
        $this->assertNotEmpty($detailPenduduk->json('data.interpretation.example_reading'));
        $this->assertNotEmpty($detailPenduduk->json('data.interpretation.methodology_note'));

        $detailIpm = $this->getJson('/api/v1/tables/ipm-banyuasin')
            ->assertOk()
            ->assertJsonPath('data.id', 'ipm-banyuasin')
            ->assertJsonCount(3, 'data.interpretation.key_insights');

        $this->assertNotEmpty($detailIpm->json('data.interpretation.definition'));
        $this->assertNotEmpty($detailIpm->json('data.interpretation.how_to_read'));
        $this->assertNotEmpty($detailIpm->json('data.interpretation.example_reading'));
        $this->assertNotEmpty($detailIpm->json('data.interpretation.methodology_note'));

        $this->getJson('/api/v1/tables/tidak-ada')
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }

    public function test_news_endpoints_work(): void
    {
        $this->getJson('/api/v1/news')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(6, 'data');

        $this->getJson('/api/v1/news?category=Kegiatan')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data');

        $this->getJson('/api/v1/news/brs-ipm-banyuasin-2025')
            ->assertOk()
            ->assertJsonPath('data.id', 'brs-ipm-banyuasin-2025');

        $this->getJson('/api/v1/news/tidak-ada')
            ->assertNotFound();
    }

    public function test_publications_endpoints_work(): void
    {
        $this->getJson('/api/v1/publications')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(6, 'data');

        $this->getJson('/api/v1/publications/banyuasin-dalam-angka-2026')
            ->assertOk()
            ->assertJsonPath('data.id', 'banyuasin-dalam-angka-2026');

        $this->getJson('/api/v1/publications/tidak-ada')
            ->assertNotFound();
    }

    public function test_service_request_store_validation_and_lookup(): void
    {
        $this->postJson('/api/v1/service-requests', [
            'type' => 'invalid',
        ])->assertUnprocessable();

        $create = $this->postJson('/api/v1/service-requests', [
            'type' => 'audiensi',
            'full_name' => 'Siti Aminah',
            'email' => 'siti@example.com',
            'phone' => '081234567890',
            'institution' => 'Pemkab Banyuasin',
            'subject' => 'Audiensi Satu Data',
            'description' => 'Diskusi integrasi indikator daerah.',
            'preferred_date' => '2026-12-30',
        ]);

        $create->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.type', 'audiensi')
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.preferred_date', '2026-12-30')
            ->assertJsonMissingPath('data.full_name')
            ->assertJsonMissingPath('data.email')
            ->assertJsonMissingPath('data.phone')
            ->assertJsonMissingPath('data.institution')
            ->assertJsonMissingPath('data.subject')
            ->assertJsonMissingPath('data.description')
            ->assertJsonMissingPath('data.admin_notes');

        $ticketCode = (string) $create->json('data.ticket_code');
        $this->assertMatchesRegularExpression('/^BPS-1607-\d{8}-[A-Z0-9]{10}$/', $ticketCode);

        $this->assertDatabaseHas('service_requests', [
            'ticket_code' => $ticketCode,
            'full_name' => 'Siti Aminah',
            'email' => 'siti@example.com',
        ]);

        $lookup = $this->getJson("/api/v1/service-requests/{$ticketCode}")
            ->assertOk()
            ->assertJsonPath('data.ticket_code', $ticketCode)
            ->assertJsonPath('data.type', 'audiensi')
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.preferred_date', '2026-12-30')
            ->assertJsonMissingPath('data.full_name')
            ->assertJsonMissingPath('data.email')
            ->assertJsonMissingPath('data.phone')
            ->assertJsonMissingPath('data.institution')
            ->assertJsonMissingPath('data.subject')
            ->assertJsonMissingPath('data.description')
            ->assertJsonMissingPath('data.admin_notes');

        $this->assertSame(
            ['ticket_code', 'type', 'status', 'preferred_date'],
            array_keys((array) $lookup->json('data'))
        );

        $this->getJson('/api/v1/service-requests/BPS-1607-00000000-XXXXXXXXXX')
            ->assertNotFound();
    }

    public function test_rate_limiting_protects_ticket_lookup_and_submissions(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.1'])
                ->getJson('/api/v1/service-requests/BPS-1607-00000000-AAAAAAAAAA')
                ->assertNotFound();
        }
        $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.1'])
            ->getJson('/api/v1/service-requests/BPS-1607-00000000-AAAAAAAAAA')
            ->assertTooManyRequests()
            ->assertJsonPath('success', false);

        $validRequestPayload = [
            'type' => 'permohonan_data',
            'full_name' => 'Pemohon Uji',
            'email' => 'uji@example.com',
            'phone' => '081200000000',
            'subject' => 'Uji Rate Limit',
            'description' => 'Pengujian pembatasan spam.',
        ];
        for ($i = 0; $i < 5; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.2'])
                ->postJson('/api/v1/service-requests', $validRequestPayload)
                ->assertCreated();
        }
        $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.2'])
            ->postJson('/api/v1/service-requests', $validRequestPayload)
            ->assertTooManyRequests()
            ->assertJsonPath('success', false);

        $validSurveyPayload = [
            'service_used' => 'Tabel Indikator Strategis',
            'rating_overall' => 5,
            'rating_data_quality' => 5,
            'rating_service_speed' => 5,
            'rating_ease_of_access' => 5,
        ];
        for ($i = 0; $i < 5; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.3'])
                ->postJson('/api/v1/surveys', $validSurveyPayload)
                ->assertCreated();
        }
        $this->withServerVariables(['REMOTE_ADDR' => '10.10.0.3'])
            ->postJson('/api/v1/surveys', $validSurveyPayload)
            ->assertTooManyRequests()
            ->assertJsonPath('success', false);
    }

    public function test_survey_store_validation_and_summary(): void
    {
        $this->postJson('/api/v1/surveys', [
            'service_used' => 'Publikasi Statistik',
            'rating_overall' => 6,
        ])->assertUnprocessable();

        $this->postJson('/api/v1/surveys', [
            'respondent_name' => 'Andi',
            'service_used' => 'Tabel Indikator Strategis',
            'rating_overall' => 5,
            'rating_data_quality' => 4,
            'rating_service_speed' => 5,
            'rating_ease_of_access' => 4,
            'feedback' => 'Sangat membantu.',
        ])->assertCreated();

        $this->postJson('/api/v1/surveys', [
            'service_used' => 'Berita Statistik',
            'rating_overall' => 4,
            'rating_data_quality' => 4,
            'rating_service_speed' => 4,
            'rating_ease_of_access' => 4,
        ])->assertCreated();

        $this->getJson('/api/v1/surveys/summary')
            ->assertOk()
            ->assertJsonPath('data.total_responses', 2)
            ->assertJsonPath('data.avg_overall', 4.5);
    }
}
