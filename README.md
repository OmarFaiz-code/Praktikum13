# Blog NestJS (Modul 13 - Materi Praktikum)

REST API Blog Post (NestJS + TypeORM + MySQL XAMPP + JWT + Multer) untuk ReactJS Modul 12.

## Menjalankan
1. Start MySQL di XAMPP, buat database `blog_nest` di phpMyAdmin.
2. `npm install`
3. Sesuaikan `.env` (DB_PASSWORD bila MySQL memakai password).
4. `npm run start:dev`  ->  http://localhost:3000/api
5. (Opsional) `./test-api.sh` menjalankan 15 pengujian setara Postman (butuh `curl`).

## Endpoint
| Method | Endpoint | Token |
|---|---|---|
| POST | /api/auth/register | - |
| POST | /api/auth/login | - |
| GET | /api/auth/me | Ya |
| POST | /api/auth/logout | Ya |
| GET | /api/posts, /api/posts/:id, /api/posts/:id/file | - |
| POST | /api/posts | Ya |
| POST / PATCH | /api/posts/:id (`_method=PATCH`, `remove_file=1`) | Ya |
| DELETE | /api/posts/:id | Ya |

Frontend: set `VITE_API_URL=http://localhost:3000/api` pada ReactJS Modul 12.
