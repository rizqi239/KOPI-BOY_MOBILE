# KOPI BOY API

Backend REST API untuk aplikasi Flutter KOPI BOY menggunakan Next.js Route
Handlers dan Neon PostgreSQL.

## Endpoint

- `GET /api/health` - memeriksa koneksi database
- `POST /api/init` - membuat tabel dan data menu awal
- `GET|POST /api/menu`
- `PUT|DELETE /api/menu/:id`
- `GET|POST /api/orders`
- `DELETE /api/orders/:id`
- `GET|POST /api/expenses`
- `PUT|DELETE /api/expenses/:id`

## Deploy ke Vercel

1. Masuk ke proyek Vercel dan buka **Storage**.
2. Tambahkan integrasi **Neon**.
3. Hubungkan database Neon ke proyek Vercel.
4. Pastikan environment variable `DATABASE_URL` tersedia.
5. Deploy folder `backend` sebagai root project Vercel.

CLI alternatif:

```powershell
cd backend
vercel
vercel integration add neon
vercel env pull .env.local --yes
vercel --prod
```

Setelah deployment, buka `/api/health`. Jika berhasil, panggil
`POST /api/init` sekali untuk membuat tabel dan menu awal.

## Hubungkan Flutter

Build APK dengan domain Vercel:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://domain.vercel.app
```

Kelas API Flutter tersedia di `lib/api_service.dart`.
