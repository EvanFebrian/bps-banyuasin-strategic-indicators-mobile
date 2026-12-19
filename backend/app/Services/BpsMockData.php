<?php

namespace App\Services;

class BpsMockData
{
    /**
     * @return array<int, array<string, mixed>>
     */
    public static function indicators(): array
    {
        return [
            [
                'id' => 'jumlah-penduduk',
                'title' => 'Jumlah Penduduk',
                'value' => '857.420',
                'unit' => 'Jiwa',
                'period' => '2025',
                'change' => '+1,12% YoY',
                'trend' => 'up',
                'category' => 'Kependudukan',
                'table_id' => 'penduduk-kecamatan',
            ],
            [
                'id' => 'ipm',
                'title' => 'Indeks Pembangunan Manusia',
                'value' => '71,48',
                'unit' => 'Poin',
                'period' => '2025',
                'change' => '+0,64 Poin',
                'trend' => 'up',
                'category' => 'Sosial',
                'table_id' => 'ipm-banyuasin',
            ],
            [
                'id' => 'kemiskinan',
                'title' => 'Persentase Penduduk Miskin',
                'value' => '9,36',
                'unit' => 'Persen',
                'period' => '2025',
                'change' => '-0,42% poin',
                'trend' => 'down',
                'category' => 'Sosial',
                'table_id' => 'kemiskinan-banyuasin',
            ],
            [
                'id' => 'pertumbuhan-ekonomi',
                'title' => 'Laju Pertumbuhan Ekonomi',
                'value' => '5,18',
                'unit' => 'Persen',
                'period' => '2025',
                'change' => '+0,27% poin',
                'trend' => 'up',
                'category' => 'Ekonomi',
                'table_id' => 'pdrb-lapangan-usaha',
            ],
            [
                'id' => 'tpt',
                'title' => 'Tingkat Pengangguran Terbuka',
                'value' => '4,21',
                'unit' => 'Persen',
                'period' => '2025',
                'change' => '-0,35% poin',
                'trend' => 'down',
                'category' => 'Sosial',
                'table_id' => 'ipm-banyuasin',
            ],
            [
                'id' => 'inflasi',
                'title' => 'Inflasi (YoY)',
                'value' => '2,45',
                'unit' => 'Persen',
                'period' => 'Nov 2026',
                'change' => 'Terkendali',
                'trend' => 'stable',
                'category' => 'Ekonomi',
                'table_id' => 'pdrb-lapangan-usaha',
            ],
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function tables(): array
    {
        return [
            [
                'id' => 'penduduk-kecamatan',
                'title' => 'Jumlah Penduduk Menurut Kecamatan di Kabupaten Banyuasin (2023–2025)',
                'category' => 'Kependudukan',
                'unit' => 'Jiwa',
                'period' => '2023–2025',
                'updated_at' => '2026-06-15',
                'source' => 'BPS Kabupaten Banyuasin (Data Contoh)',
                'columns' => ['Kecamatan', '2023', '2024', '2025'],
                'rows' => [
                    ['Talang Kelapa', '161.420', '163.880', '166.310'],
                    ['Banyuasin III', '71.150', '72.090', '73.040'],
                    ['Banyuasin I', '58.410', '59.120', '59.890'],
                    ['Betung', '54.960', '55.730', '56.490'],
                    ['Rambutan', '45.820', '46.390', '47.010'],
                    ['Muara Padang', '38.240', '38.710', '39.210'],
                    ['Sembawa', '36.910', '37.450', '37.980'],
                    ['Banyuasin II', '31.780', '32.110', '32.490'],
                    ['Tanjung Lago', '37.650', '38.120', '38.620'],
                    ['Rantau Bayur', '40.120', '40.680', '41.230'],
                ],
                'chart' => [
                    'type' => 'bar',
                    'x_label' => 'Kecamatan',
                    'y_label' => 'Jumlah Penduduk 2025 (Jiwa)',
                    'points' => [
                        ['label' => 'Talang Kelapa', 'value' => 166310],
                        ['label' => 'Banyuasin III', 'value' => 73040],
                        ['label' => 'Banyuasin I', 'value' => 59890],
                        ['label' => 'Betung', 'value' => 56490],
                        ['label' => 'Rambutan', 'value' => 47010],
                        ['label' => 'Muara Padang', 'value' => 39210],
                        ['label' => 'Sembawa', 'value' => 37980],
                        ['label' => 'Banyuasin II', 'value' => 32490],
                    ],
                ],
            ],
            [
                'id' => 'ipm-banyuasin',
                'title' => 'Indeks Pembangunan Manusia (IPM) Kabupaten Banyuasin (2021–2025)',
                'category' => 'Sosial',
                'unit' => 'Poin',
                'period' => '2021–2025',
                'updated_at' => '2026-05-20',
                'source' => 'BPS Kabupaten Banyuasin (Data Contoh)',
                'columns' => ['Komponen', '2021', '2022', '2023', '2024', '2025'],
                'rows' => [
                    ['IPM Banyuasin', '68,72', '69,45', '70,18', '70,84', '71,48'],
                    ['Umur Harapan Hidup (Tahun)', '69,34', '69,62', '69,91', '70,15', '70,42'],
                    ['Harapan Lama Sekolah (Tahun)', '12,08', '12,15', '12,24', '12,35', '12,48'],
                    ['Rata-rata Lama Sekolah (Tahun)', '7,51', '7,62', '7,74', '7,89', '8,02'],
                    ['Pengeluaran Per Kapita (Rp Ribu)', '10.120', '10.480', '10.890', '11.240', '11.610'],
                ],
                'chart' => [
                    'type' => 'line',
                    'x_label' => 'Tahun',
                    'y_label' => 'Nilai IPM (Poin)',
                    'points' => [
                        ['label' => '2021', 'value' => 68.72],
                        ['label' => '2022', 'value' => 69.45],
                        ['label' => '2023', 'value' => 70.18],
                        ['label' => '2024', 'value' => 70.84],
                        ['label' => '2025', 'value' => 71.48],
                    ],
                ],
            ],
            [
                'id' => 'kemiskinan-banyuasin',
                'title' => 'Persentase dan Jumlah Penduduk Miskin Kabupaten Banyuasin (2021–2025)',
                'category' => 'Sosial',
                'unit' => 'Persen / Ribu Jiwa',
                'period' => '2021–2025',
                'updated_at' => '2026-04-10',
                'source' => 'BPS Kabupaten Banyuasin (Data Contoh)',
                'columns' => ['Tahun', 'Persentase (%)', 'Jumlah (Ribu Jiwa)', 'Garis Kemiskinan (Rp)'],
                'rows' => [
                    ['2021', '10,85', '93,40', '468.250'],
                    ['2022', '10,41', '90,15', '495.800'],
                    ['2023', '10,12', '88,20', '522.400'],
                    ['2024', '9,78', '85,60', '548.900'],
                    ['2025', '9,36', '82,10', '571.300'],
                ],
                'chart' => [
                    'type' => 'line',
                    'x_label' => 'Tahun',
                    'y_label' => 'Persentase Penduduk Miskin (%)',
                    'points' => [
                        ['label' => '2021', 'value' => 10.85],
                        ['label' => '2022', 'value' => 10.41],
                        ['label' => '2023', 'value' => 10.12],
                        ['label' => '2024', 'value' => 9.78],
                        ['label' => '2025', 'value' => 9.36],
                    ],
                ],
            ],
            [
                'id' => 'pdrb-lapangan-usaha',
                'title' => 'Laju Pertumbuhan PDRB ADHK Menurut Lapangan Usaha (2023–2025)',
                'category' => 'Ekonomi',
                'unit' => 'Persen',
                'period' => '2023–2025',
                'updated_at' => '2026-07-02',
                'source' => 'BPS Kabupaten Banyuasin (Data Contoh)',
                'columns' => ['Lapangan Usaha', '2023 (%)', '2024 (%)', '2025 (%)'],
                'rows' => [
                    ['Pertanian, Kehutanan & Perikanan', '4,12', '4,35', '4,68'],
                    ['Industri Pengolahan', '5,04', '5,29', '5,52'],
                    ['Perdagangan Besar & Eceran', '5,61', '5,80', '6,04'],
                    ['Konstruksi', '4,45', '4,72', '4,98'],
                    ['Transportasi & Pergudangan', '6,20', '6,48', '6,75'],
                    ['Informasi & Komunikasi', '7,15', '7,42', '7,81'],
                    ['Total PDRB Banyuasin', '4,76', '4,91', '5,18'],
                ],
                'chart' => [
                    'type' => 'bar',
                    'x_label' => 'Lapangan Usaha',
                    'y_label' => 'Pertumbuhan 2025 (%)',
                    'points' => [
                        ['label' => 'Pertanian', 'value' => 4.68],
                        ['label' => 'Industri', 'value' => 5.52],
                        ['label' => 'Perdagangan', 'value' => 6.04],
                        ['label' => 'Konstruksi', 'value' => 4.98],
                        ['label' => 'Transportasi', 'value' => 6.75],
                        ['label' => 'Infokom', 'value' => 7.81],
                    ],
                ],
            ],
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function news(): array
    {
        return [
            [
                'id' => 'brs-pertumbuhan-ekonomi-2025',
                'title' => 'Pertumbuhan Ekonomi Kabupaten Banyuasin Tahun 2025 Mencapai 5,18 Persen',
                'category' => 'Berita Resmi Statistik',
                'release_date' => '2026-02-05',
                'summary' => 'Ekonomi Banyuasin tumbuh menguat didorong sektor pertanian, industri pengolahan, dan perdagangan.',
                'content' => "Badan Pusat Statistik (BPS) Kabupaten Banyuasin mencatat laju pertumbuhan ekonomi tahun 2025 sebesar 5,18 persen dibandingkan tahun sebelumnya.\n\nPertumbuhan tertinggi berasal dari lapangan usaha Informasi dan Komunikasi sebesar 7,81 persen, diikuti Transportasi dan Pergudangan sebesar 6,75 persen. Sementara itu, sektor Pertanian, Kehutanan, dan Perikanan tetap menjadi penopang utama struktur perekonomian Kabupaten Banyuasin.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'brs-ipm-banyuasin-2025',
                'title' => 'IPM Kabupaten Banyuasin Tahun 2025 Meningkat ke Status Tinggi (71,48)',
                'category' => 'Berita Resmi Statistik',
                'release_date' => '2026-01-18',
                'summary' => 'Seluruh dimensi pembentuk IPM—kesehatan, pendidikan, dan standar hidup layak—mengalami peningkatan.',
                'content' => "Indeks Pembangunan Manusia (IPM) Kabupaten Banyuasin pada tahun 2025 mencapai 71,48, meningkat 0,64 poin dibandingkan capaian tahun 2024 sebesar 70,84.\n\nKenaikan ini didukung oleh meningkatnya Umur Harapan Hidup menjadi 70,42 tahun, Harapan Lama Sekolah menjadi 12,48 tahun, serta pertumbuhan pengeluaran per kapita masyarakat yang disesuaikan.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'brs-kemiskinan-2025',
                'title' => 'Persentase Penduduk Miskin Banyuasin Turun Menjadi 9,36 Persen',
                'category' => 'Berita Resmi Statistik',
                'release_date' => '2026-01-09',
                'summary' => 'Jumlah penduduk miskin berkurang sekitar 3,5 ribu jiwa dibanding periode tahun sebelumnya.',
                'content' => "Persentase penduduk miskin di Kabupaten Banyuasin pada tahun 2025 tercatat sebesar 9,36 persen, turun 0,42 persen poin dibandingkan tahun 2024 yang sebesar 9,78 persen.\n\nPenurunan tingkat kemiskinan sejalan dengan stabilitas harga kebutuhan pokok dan peningkatan serapan tenaga kerja di sektor pertanian serta perdagangan.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'sosialisasi-desa-cantik-2026',
                'title' => 'BPS Banyuasin Perluas Pembinaan Desa Cinta Statistik (Desa Cantik)',
                'category' => 'Kegiatan',
                'release_date' => '2026-08-12',
                'summary' => 'Pembinaan literasi statistik tingkat desa guna memperkuat kualitas data perencanaan pembangunan daerah.',
                'content' => "Dalam rangka mewujudkan Satu Data Indonesia hingga tingkat desa, BPS Kabupaten Banyuasin memperluas program pembinaan Desa Cinta Statistik (Desa Cantik) pada tahun 2026.\n\nMelalui pelatihan pengelolaan data kependudukan, potensi pertanian, dan monografi desa, perangkat desa diharapkan mampu menghasilkan data yang akurat, mutakhir, dan mudah dimanfaatkan.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'rilis-produksi-padi-2026',
                'title' => 'Banyuasin Pertahankan Posisi Sentra Produksi Padi di Sumatera Selatan',
                'category' => 'Berita Resmi Statistik',
                'release_date' => '2026-09-03',
                'summary' => 'Optimalisasi lahan rawa dan panen raya menjaga pasokan beras daerah sepanjang tahun.',
                'content' => "Berdasarkan hasil survei Kerangka Sampel Area (KSA), Kabupaten Banyuasin kembali mencatatkan kontribusi produksi padi terbesar di Provinsi Sumatera Selatan.\n\nPeningkatan produktivitas didukung oleh perbaikan jaringan irigasi pasang surut, penggunaan benih unggul, serta pendampingan teknis bagi kelompok tani.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'pelayanan-statistik-terpadu-2026',
                'title' => 'Peningkatan Layanan Konsultasi dan Permohonan Data Statistik Terpadu',
                'category' => 'Informasi Layanan',
                'release_date' => '2026-10-20',
                'summary' => 'Masyarakat kini dapat mengajukan permohonan data dan jadwal audiensi secara daring melalui aplikasi.',
                'content' => "Untuk mempercepat layanan kepada masyarakat, akademisi, dan instansi pemerintah, BPS Kabupaten Banyuasin menghadirkan kanal layanan permohonan data serta penjadwalan audiensi secara daring.\n\nSetiap pengajuan akan memperoleh kode tiket otomatis agar pemohon dapat memantau progres tindak lanjut secara transparan.",
                'source_url' => 'https://banyuasinkab.bps.go.id/',
            ],
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function publications(): array
    {
        return [
            [
                'id' => 'banyuasin-dalam-angka-2026',
                'title' => 'Kabupaten Banyuasin Dalam Angka 2026',
                'catalog_no' => '1102001.1607',
                'publication_no' => '16070.2601',
                'issn' => '2355-4891',
                'release_date' => '2026-02-28',
                'file_size' => '12,4 MB',
                'abstract' => 'Publikasi tahunan komprehensif yang menyajikan data geografi, pemerintahan, penduduk, sosial, kesejahteraan rakyat, pertanian, industri, dan PDRB Kabupaten Banyuasin.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'pdrb-banyuasin-lapangan-usaha-2021-2025',
                'title' => 'PDRB Kabupaten Banyuasin Menurut Lapangan Usaha 2021–2025',
                'catalog_no' => '9302021.1607',
                'publication_no' => '16070.2604',
                'issn' => '2621-1042',
                'release_date' => '2026-04-06',
                'file_size' => '4,8 MB',
                'abstract' => 'Menyajikan tinjauan perkembangan perekonomian Kabupaten Banyuasin secara deskriptif beserta tabel-tabel PDRB atas dasar harga berlaku dan harga konstan 2010.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'statistik-kesejahteraan-rakyat-2025',
                'title' => 'Statistik Kesejahteraan Rakyat Kabupaten Banyuasin 2025',
                'catalog_no' => '4101002.1607',
                'publication_no' => '16070.2518',
                'issn' => '2548-7710',
                'release_date' => '2025-12-19',
                'file_size' => '3,6 MB',
                'abstract' => 'Gambaran kondisi sosial ekonomi rumah tangga berdasarkan hasil Survei Sosial Ekonomi Nasional (Susenas) meliputi pendidikan, kesehatan, perumahan, dan konsumsi.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'indikator-ekonomi-banyuasin-2025',
                'title' => 'Indikator Ekonomi Kabupaten Banyuasin 2025',
                'catalog_no' => '9201001.1607',
                'publication_no' => '16070.2522',
                'issn' => '-',
                'release_date' => '2025-12-30',
                'file_size' => '5,1 MB',
                'abstract' => 'Kumpulan indikator makroekonomi strategis seperti inflasi, ketenagakerjaan, kemiskinan, pertumbuhan ekonomi, dan perkembangan sektor unggulan daerah.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'statistik-daerah-banyuasin-2026',
                'title' => 'Statistik Daerah Kabupaten Banyuasin 2026',
                'catalog_no' => '1101002.1607',
                'publication_no' => '16070.2611',
                'issn' => '2407-9932',
                'release_date' => '2026-09-25',
                'file_size' => '6,2 MB',
                'abstract' => 'Analisis ringkas dan visual mengenai capaian pembangunan di berbagai sektor yang disajikan dalam format infografis dan ulasan populer.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
            [
                'id' => 'banyuasin-iii-dalam-angka-2026',
                'title' => 'Kecamatan Banyuasin III Dalam Angka 2026',
                'catalog_no' => '1102001.1607030',
                'publication_no' => '16070.2615',
                'issn' => '-',
                'release_date' => '2026-09-26',
                'file_size' => '3,1 MB',
                'abstract' => 'Publikasi tingkat kecamatan yang memuat data pokok desa/kelurahan, sarana pendidikan, fasilitas kesehatan, dan potensi ekonomi Kecamatan Banyuasin III.',
                'cover_url' => '',
                'pdf_url' => 'https://banyuasinkab.bps.go.id/',
            ],
        ];
    }
}
