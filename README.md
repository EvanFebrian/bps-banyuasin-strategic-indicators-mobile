# BPS Banyuasin Strategic Indicators Mobile

[![CI](https://github.com/EvanFebrian/bps-banyuasin-strategic-indicators-mobile/actions/workflows/ci.yml/badge.svg)](https://github.com/EvanFebrian/bps-banyuasin-strategic-indicators-mobile/actions/workflows/ci.yml)

**Aplikasi Mobile Visualisasi Tabel Indikator Strategis, Representasi Grafik, & Panduan Interpretasi Data Statistik — BPS Kabupaten Banyuasin**

Monorepo aplikasi mobile publik dan REST API untuk **BPS Kabupaten Banyuasin** (kode wilayah `1607`). Fokus utama proyek ini adalah menyajikan **Tabel Indikator Strategis** resmi yang nyaman dibaca di layar smartphone (kolom pertama terkunci / *sticky column*), dilengkapi **representasi grafik interaktif** serta **panduan cara membaca dan menginterpretasi data** pada setiap tabel agar tren sosial-ekonomi daerah lebih mudah dipahami masyarakat, akademisi, dan pemangku kebijakan.

---

## Fitur Utama

1. **Tabel Indikator Strategis *(Fitur Unggulan)***:
   - Ringkasan kartu indikator utama (KPI): Jumlah Penduduk, IPM, Persentase Penduduk Miskin, Laju Pertumbuhan Ekonomi, TPT, dan Inflasi YoY.
   - Pencarian tabel, filter kategori (`Semua`, `Tersimpan`, `Kependudukan`, `Sosial`, `Ekonomi`), tabel dengan *sticky column* (`data_table_2`), toggle **Tabel ↔ Grafik & Interpretasi**, salin format CSV & ringkasan, bookmark, dan *offline cache*.
   - Bagian **Grafik & Interpretasi** menampilkan grafik visualisasi di bagian atas dan panduan interpretasi data tepat di bawahnya dalam satu halaman: definisi indikator, panduan satuan & struktur tabel, contoh interpretasi angka Banyuasin, sorotan tren utama, dan catatan konsep/metodologi BPS.
2. **Berita & BRS**: Daftar Berita Resmi Statistik dan kegiatan, filter kategori, pencarian, halaman detail, dan tautan sumber resmi ke `banyuasinkab.bps.go.id`.
3. **Publikasi Statistik**: Katalog publikasi (nomor katalog, nomor publikasi, ISSN, tanggal rilis, ukuran berkas), filter tahun rilis, abstraksi, fitur salin sitasi/kutipan, dan tombol buka/unduh PDF.
4. **Layanan Audiensi & Permohonan Data**: Form pengajuan layanan terpadu dengan validasi, kode tiket acak otomatis (`BPS-1607-YYYYMMDD-XXXXXXXXXX`), riwayat tiket tersimpan lokal di perangkat, tombol salin kode tiket, pembatasan laju (*rate limit*), dan cek status tiket tanpa menampilkan data pribadi pemohon.
5. **Survei Kepuasan Konsumen**: Ringkasan indeks kepuasan pengguna lengkap dengan grafik batang rincian skor per aspek dan form penilaian bintang skala 1–5.
6. **Tentang & Kebijakan Privasi**: Informasi Pelayanan Statistik Terpadu (PST) BPS Kabupaten Banyuasin, atribusi resmi sumber data, dan kebijakan privasi pengguna.
7. **Mode Tampilan (Terang / Gelap / Sistem)**: Dukungan tema Material 3 *Light Mode* dan *Dark Mode* yang preferensinya tersimpan secara lokal di perangkat.

---

## Arsitektur & Teknologi

```text
bps-banyuasin-strategic-indicators-mobile/
├── .github/workflows/ci.yml  # GitHub Actions CI (Laravel Tests + Flutter Analyze & Tests)
├── backend/                  # Laravel REST API + Service Layer + Caching + SQLite/MySQL
└── mobile/                   # Flutter (Clean Architecture + BLoC/Cubit + GoRouter + Dio + GetIt)
```

- **Mobile (`mobile/`)**: Flutter, `flutter_bloc` (Cubit), `go_router`, `dio`, `get_it`, `data_table_2`, `fl_chart`, `shared_preferences`, `url_launcher`, `intl`, unit & widget tests (`bloc_test`, `mocktail`).
- **Backend (`backend/`)**: Laravel REST API, Service Layer (`BpsApiService`), caching respons Web API BPS, Form Request validation, Eloquent migrations & models, feature tests (`phpunit`).

---

## Menjalankan Backend (`backend/`)

```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --force
php artisan serve --host=0.0.0.0 --port=8000
```

Endpoint API tersedia di `http://127.0.0.1:8000/api/v1/...`:
- `GET /health`
- `GET /indicators`
- `GET /tables` & `GET /tables/{id}`
- `GET /news` & `GET /news/{id}`
- `GET /publications` & `GET /publications/{id}`
- `POST /service-requests` & `GET /service-requests/{ticketCode}`
- `POST /surveys` & `GET /surveys/summary`

Menjalankan pengujian backend:

```powershell
cd backend
php artisan test
```

---

## Menghubungkan ke Web API Resmi BPS

Secara bawaan backend menggunakan **data contoh (`mock`)** berformat identik BPS Kabupaten Banyuasin agar aplikasi langsung dapat diuji tanpa API Key.

Saat Anda sudah memiliki API Key dari `https://webapi.bps.go.id/`, sesuaikan `backend/.env`:

```env
BPS_API_BASE_URL=https://webapi.bps.go.id/v1/api
BPS_API_KEY=ISI_API_KEY_BPS_ANDA
BPS_DOMAIN=1607
BPS_CACHE_TTL=3600
BPS_USE_MOCK=false
```

### Beralih dari SQLite ke MySQL (Laragon)

Untuk tahap staging/produksi, aktifkan MySQL di Laragon lalu ubah `backend/.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=sibanyuasin
DB_USERNAME=root
DB_PASSWORD=
```

Setelah itu jalankan `php artisan migrate`.

---

## Menjalankan Aplikasi Mobile (`mobile/`)

- **Chrome (Web)**:
  ```powershell
  cd mobile
  flutter run -d chrome
  ```
- **Android Emulator** *(default otomatis memakai `http://10.0.2.2:8000/api/v1`)*:
  ```powershell
  cd mobile
  flutter run
  ```
- **HP Android Asli (USB)**:
  ```powershell
  adb reverse tcp:8000 tcp:8000
  cd mobile
  flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
  ```

Menjalankan analisis kode & pengujian mobile:

```powershell
cd mobile
flutter analyze
flutter test
```

---

## CI/CD (GitHub Actions)

Repositori ini menggunakan workflow otomatis di [`.github/workflows/ci.yml`](.github/workflows/ci.yml) yang berjalan pada setiap `push` dan `pull_request` ke branch `main` (serta pemicu manual `workflow_dispatch`):

- **Backend (Laravel Tests)**: Menyiapkan PHP 8.4 beserta ekstensi yang dibutuhkan, menginstal dependensi Composer dengan cache, menyiapkan `.env` pengujian, lalu menjalankan `php artisan test` menggunakan database SQLite in-memory.
- **Mobile (Flutter Analyze & Tests)**: Menyiapkan Flutter channel `stable` dengan cache, menginstal paket melalui `flutter pub get`, menjalankan analisis statis `flutter analyze`, dan menjalankan unit serta widget test dengan `flutter test`.
