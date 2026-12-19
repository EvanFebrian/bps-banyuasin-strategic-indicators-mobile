<?php

return [
    'base_url' => rtrim((string) env('BPS_API_BASE_URL', 'https://webapi.bps.go.id/v1/api'), '/'),
    'api_key' => (string) env('BPS_API_KEY', ''),
    'domain' => (string) env('BPS_DOMAIN', '1607'),
    'cache_ttl' => (int) env('BPS_CACHE_TTL', 3600),
    'use_mock' => filter_var(env('BPS_USE_MOCK', true), FILTER_VALIDATE_BOOLEAN),
];
