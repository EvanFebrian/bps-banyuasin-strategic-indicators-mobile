<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Throwable;

class BpsApiService
{
    public function domain(): string
    {
        return (string) config('bps.domain', '1607');
    }

    public function shouldUseMock(): bool
    {
        return (bool) config('bps.use_mock', true) || empty(config('bps.api_key'));
    }

    public function dataSourceLabel(): string
    {
        return $this->shouldUseMock() ? 'mock' : 'bps_api';
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function getNews(int $page = 1, ?string $keyword = null, ?string $category = null): array
    {
        if ($this->shouldUseMock()) {
            $items = BpsMockData::news();
        } else {
            $cacheKey = sprintf('bps:%s:news:p%d:q%s', $this->domain(), $page, md5((string) $keyword));

            $items = Cache::remember($cacheKey, $this->cacheTtl(), function () use ($page, $keyword): array {
                $payload = $this->requestBps('list/model/news', [
                    'domain' => $this->domain(),
                    'lang' => 'ind',
                    'page' => $page,
                    'keyword' => $keyword,
                ]);

                $rows = $this->extractListRows($payload);
                if ($rows === []) {
                    return $this->filterByKeyword(BpsMockData::news(), $keyword, ['title', 'summary', 'category']);
                }

                return array_map(fn (array $item): array => [
                    'id' => (string) ($item['news_id'] ?? $item['id'] ?? ''),
                    'title' => (string) ($item['title'] ?? ''),
                    'category' => (string) ($item['newscat_name'] ?? 'Berita'),
                    'release_date' => (string) ($item['rl_date'] ?? ''),
                    'summary' => Str::limit(strip_tags((string) ($item['news'] ?? '')), 180),
                    'content' => strip_tags((string) ($item['news'] ?? '')),
                    'source_url' => (string) ($item['link'] ?? 'https://banyuasinkab.bps.go.id/'),
                ], $rows);
            });
        }

        if ($category !== null && $category !== '' && strtolower($category) !== 'semua') {
            $items = array_values(array_filter(
                $items,
                fn (array $item): bool => strcasecmp((string) ($item['category'] ?? ''), $category) === 0
            ));
        }

        return $this->filterByKeyword($items, $keyword, ['title', 'summary', 'category']);
    }

    /**
     * @return array<string, mixed>|null
     */
    public function getNewsDetail(string $id): ?array
    {
        if ($this->shouldUseMock()) {
            return $this->findById(BpsMockData::news(), $id);
        }

        $cacheKey = sprintf('bps:%s:news:detail:%s', $this->domain(), $id);

        return Cache::remember($cacheKey, $this->cacheTtl(), function () use ($id): ?array {
            $payload = $this->requestBps("view/domain/{$this->domain()}/model/news/lang/ind/id/{$id}");
            $data = $payload['data'] ?? null;
            if (! is_array($data)) {
                return $this->findById(BpsMockData::news(), $id);
            }

            return [
                'id' => (string) ($data['news_id'] ?? $id),
                'title' => (string) ($data['title'] ?? ''),
                'category' => (string) ($data['newscat_name'] ?? 'Berita'),
                'release_date' => (string) ($data['rl_date'] ?? ''),
                'summary' => Str::limit(strip_tags((string) ($data['news'] ?? '')), 180),
                'content' => strip_tags((string) ($data['news'] ?? '')),
                'source_url' => (string) ($data['link'] ?? 'https://banyuasinkab.bps.go.id/'),
            ];
        });
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function getIndicators(): array
    {
        if ($this->shouldUseMock()) {
            return BpsMockData::indicators();
        }

        $cacheKey = sprintf('bps:%s:indicators', $this->domain());

        return Cache::remember($cacheKey, $this->cacheTtl(), function (): array {
            $payload = $this->requestBps('list/model/indicators', [
                'domain' => $this->domain(),
                'lang' => 'ind',
            ]);

            $rows = $this->extractListRows($payload);
            if ($rows === []) {
                return BpsMockData::indicators();
            }

            return array_map(fn (array $item): array => [
                'id' => (string) ($item['indicator_id'] ?? $item['id'] ?? ''),
                'title' => (string) ($item['title'] ?? ''),
                'value' => (string) ($item['value'] ?? '-'),
                'unit' => (string) ($item['unit'] ?? ''),
                'period' => (string) ($item['data_source'] ?? $item['rl_date'] ?? ''),
                'change' => '',
                'trend' => 'stable',
                'category' => (string) ($item['category'] ?? 'Strategis'),
                'table_id' => 'penduduk-kecamatan',
            ], $rows);
        });
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function getTables(?string $category = null, ?string $keyword = null): array
    {
        $tables = BpsMockData::tables();

        if (! $this->shouldUseMock()) {
            $cacheKey = sprintf('bps:%s:tables:q%s', $this->domain(), md5((string) $keyword));
            $liveTables = Cache::remember($cacheKey, $this->cacheTtl(), function () use ($keyword): array {
                $payload = $this->requestBps('list/model/statictable', [
                    'domain' => $this->domain(),
                    'lang' => 'ind',
                    'keyword' => $keyword,
                ]);
                $rows = $this->extractListRows($payload);
                if ($rows === []) {
                    return [];
                }

                return array_map(fn (array $item): array => [
                    'id' => (string) ($item['table_id'] ?? ''),
                    'title' => (string) ($item['title'] ?? ''),
                    'category' => (string) ($item['subj'] ?? 'Umum'),
                    'unit' => '-',
                    'period' => (string) ($item['upd_date'] ?? ''),
                    'updated_at' => (string) ($item['upd_date'] ?? ''),
                    'source' => 'BPS Kabupaten Banyuasin (Web API)',
                ], $rows);
            });

            if ($liveTables !== []) {
                $tables = $liveTables;
            }
        }

        if ($category !== null && $category !== '' && strtolower($category) !== 'semua') {
            $tables = array_values(array_filter(
                $tables,
                fn (array $t): bool => strcasecmp((string) $t['category'], $category) === 0
            ));
        }

        $tables = $this->filterByKeyword($tables, $keyword, ['title', 'category']);

        return array_map(fn (array $t): array => [
            'id' => $t['id'],
            'title' => $t['title'],
            'category' => $t['category'],
            'unit' => $t['unit'],
            'period' => $t['period'],
            'updated_at' => $t['updated_at'],
            'source' => $t['source'],
        ], $tables);
    }

    /**
     * @return array<string, mixed>|null
     */
    public function getTableDetail(string $id): ?array
    {
        $curated = $this->findById(BpsMockData::tables(), $id);
        if ($this->shouldUseMock() || $curated !== null) {
            return $curated;
        }

        $cacheKey = sprintf('bps:%s:tables:detail:%s', $this->domain(), $id);

        return Cache::remember($cacheKey, $this->cacheTtl(), function () use ($id): ?array {
            $payload = $this->requestBps("view/domain/{$this->domain()}/model/statictable/lang/ind/id/{$id}");
            $data = $payload['data'] ?? null;
            if (! is_array($data)) {
                return null;
            }

            $title = (string) ($data['title'] ?? 'Tabel Statistik BPS');
            $subject = (string) ($data['subj'] ?? 'Umum');
            $updatedAt = (string) ($data['upd_date'] ?? '');

            return [
                'id' => (string) ($data['table_id'] ?? $id),
                'title' => $title,
                'category' => $subject,
                'unit' => '-',
                'period' => $updatedAt,
                'updated_at' => $updatedAt,
                'source' => 'BPS Kabupaten Banyuasin (Web API)',
                'columns' => [],
                'rows' => [],
                'interpretation' => [
                    'definition' => "Tabel statis \"{$title}\" menyajikan data resmi kategori {$subject} untuk Kabupaten Banyuasin (kode wilayah {$this->domain()}).",
                    'how_to_read' => 'Perhatikan judul tabel, satuan yang tercantum pada kepala kolom, dan periode waktu pengamatan sebelum membandingkan angka antar-baris atau antar-tahun.',
                    'example_reading' => 'Bandingkan nilai pada kolom tahun terbaru dengan tahun sebelumnya untuk mengetahui apakah terjadi peningkatan atau penurunan.',
                    'key_insights' => [
                        'Data bersumber langsung dari publikasi resmi Web API BPS Kabupaten Banyuasin.',
                        'Periksa catatan kaki tabel untuk memahami cakupan wilayah dan definisi variabel.',
                        'Gunakan perbandingan persentase atau selisih antar-periode agar interpretasi lebih objektif.',
                    ],
                    'methodology_note' => 'Untuk metadata teknis lengkap dan catatan metodologi rinci, silakan rujuk publikasi terkait di situs resmi banyuasinkab.bps.go.id.',
                ],
            ];
        });
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function getPublications(int $page = 1, ?string $keyword = null): array
    {
        if ($this->shouldUseMock()) {
            return $this->filterByKeyword(BpsMockData::publications(), $keyword, ['title', 'abstract', 'catalog_no']);
        }

        $cacheKey = sprintf('bps:%s:publications:p%d:q%s', $this->domain(), $page, md5((string) $keyword));

        return Cache::remember($cacheKey, $this->cacheTtl(), function () use ($page, $keyword): array {
            $payload = $this->requestBps('list/model/publication', [
                'domain' => $this->domain(),
                'lang' => 'ind',
                'page' => $page,
                'keyword' => $keyword,
            ]);

            $rows = $this->extractListRows($payload);
            if ($rows === []) {
                return $this->filterByKeyword(BpsMockData::publications(), $keyword, ['title', 'abstract', 'catalog_no']);
            }

            return array_map(fn (array $item): array => [
                'id' => (string) ($item['pub_id'] ?? ''),
                'title' => (string) ($item['title'] ?? ''),
                'catalog_no' => (string) ($item['kat_no'] ?? '-'),
                'publication_no' => (string) ($item['pub_no'] ?? '-'),
                'issn' => (string) ($item['issn'] ?? '-'),
                'release_date' => (string) ($item['rl_date'] ?? ''),
                'file_size' => (string) ($item['size'] ?? '-'),
                'abstract' => strip_tags((string) ($item['abstract'] ?? '')),
                'cover_url' => (string) ($item['cover'] ?? ''),
                'pdf_url' => (string) ($item['pdf'] ?? ''),
            ], $rows);
        });
    }

    /**
     * @return array<string, mixed>|null
     */
    public function getPublicationDetail(string $id): ?array
    {
        if ($this->shouldUseMock()) {
            return $this->findById(BpsMockData::publications(), $id);
        }

        $cacheKey = sprintf('bps:%s:publications:detail:%s', $this->domain(), $id);

        return Cache::remember($cacheKey, $this->cacheTtl(), function () use ($id): ?array {
            $payload = $this->requestBps("view/domain/{$this->domain()}/model/publication/lang/ind/id/{$id}");
            $data = $payload['data'] ?? null;
            if (! is_array($data)) {
                return $this->findById(BpsMockData::publications(), $id);
            }

            return [
                'id' => (string) ($data['pub_id'] ?? $id),
                'title' => (string) ($data['title'] ?? ''),
                'catalog_no' => (string) ($data['kat_no'] ?? '-'),
                'publication_no' => (string) ($data['pub_no'] ?? '-'),
                'issn' => (string) ($data['issn'] ?? '-'),
                'release_date' => (string) ($data['rl_date'] ?? ''),
                'file_size' => (string) ($data['size'] ?? '-'),
                'abstract' => strip_tags((string) ($data['abstract'] ?? '')),
                'cover_url' => (string) ($data['cover'] ?? ''),
                'pdf_url' => (string) ($data['pdf'] ?? ''),
            ];
        });
    }

    /**
     * @param  array<string, mixed>  $params
     * @return array<string, mixed>
     */
    private function requestBps(string $path, array $params = []): array
    {
        $baseUrl = rtrim((string) config('bps.base_url'), '/');
        $apiKey = (string) config('bps.api_key');

        $url = "{$baseUrl}/".ltrim($path, '/');
        foreach ($params as $key => $value) {
            if ($value !== null && $value !== '') {
                $url .= "/{$key}/".rawurlencode((string) $value);
            }
        }
        $url .= '/key/'.rawurlencode($apiKey);

        try {
            $response = Http::timeout(15)->retry(2, 300)->acceptJson()->get($url);
            if (! $response->successful()) {
                return [];
            }

            $json = $response->json();

            return is_array($json) ? $json : [];
        } catch (Throwable) {
            // Jangan log $url atau pesan exception mentah karena URL Web API BPS memuat /key/{apiKey}.
            return [];
        }
    }

    /**
     * @param  array<string, mixed>  $payload
     * @return array<int, array<string, mixed>>
     */
    private function extractListRows(array $payload): array
    {
        $data = $payload['data'] ?? null;
        if (! is_array($data)) {
            return [];
        }

        // Format standar BPS Web API v1: data = [paginationMeta, listOfItems]
        if (isset($data[1]) && is_array($data[1])) {
            return array_values(array_filter($data[1], 'is_array'));
        }

        return array_values(array_filter($data, 'is_array'));
    }

    /**
     * @param  array<int, array<string, mixed>>  $items
     * @param  array<int, string>  $fields
     * @return array<int, array<string, mixed>>
     */
    private function filterByKeyword(array $items, ?string $keyword, array $fields): array
    {
        $q = trim((string) $keyword);
        if ($q === '') {
            return array_values($items);
        }

        return array_values(array_filter($items, function (array $item) use ($q, $fields): bool {
            foreach ($fields as $field) {
                $value = (string) ($item[$field] ?? '');
                if (stripos($value, $q) !== false) {
                    return true;
                }
            }

            return false;
        }));
    }

    /**
     * @param  array<int, array<string, mixed>>  $items
     * @return array<string, mixed>|null
     */
    private function findById(array $items, string $id): ?array
    {
        foreach ($items as $item) {
            if ((string) ($item['id'] ?? '') === $id) {
                return $item;
            }
        }

        return null;
    }

    private function cacheTtl(): int
    {
        return max(60, (int) config('bps.cache_ttl', 3600));
    }
}
