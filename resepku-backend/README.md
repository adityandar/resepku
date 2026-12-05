# ResepKu Backend API

REST API ringan untuk aplikasi mobile **ResepKu**. Dibangun menggunakan **Node.js**, **Express**, dan **SQLite bawaan (`node:sqlite`)** dengan mekanisme *auto-migration* dan *auto-seeding* saat server pertama kali dijalankan—tanpa perlu konfigurasi database eksternal.

---

## Fitur Utama

* **Zero-Config SQLite Database:** Skema tabel otomatis dibuat di `./data/resepku.db` beserta data awal saat server startup.
* **Autentikasi JWT:** Registrasi, login, dan validasi sesi (`Bearer Token`) dengan dukungan akses tamu (*guest*) untuk menjelajah resep.
* **CRUD Resep & Upload Foto:** Mendukung `multipart/form-data` untuk mengunggah foto resep (maks. 5 MB) yang disimpan lokal di `./uploads`.
* **Pencarian & Filter Multi-Parameter:** Filter berdasarkan kata kunci (judul maupun nama bahan), kategori masakan, dan batas waktu memasak.
* **Favorit & Daftar Belanja:** Toggle favorit per pengguna serta *bulk insert* item belanja dari bahan resep.
* **Dokumentasi Interaktif:** Dilengkapi **Swagger UI** dan spesifikasi **OpenAPI 3.0** (`swagger.yaml`) yang siap di-import ke Bruno atau Postman.

---

## Tech Stack

* **Runtime:** Node.js (v22.5+ / v26+, menggunakan modul native `node:sqlite`)
* **Framework:** Express.js v4
* **Auth & Security:** `jsonwebtoken`, `bcryptjs`, `cors`
* **File Upload:** `multer`
* **API Docs:** `swagger-ui-express`, `yamljs` (OpenAPI 3.0.3)

---

## Struktur Direktori

```text
resepku-backend/
├── data/                  # Otomatis dibuat untuk menyimpan file SQLite (resepku.db)
├── uploads/               # Otomatis dibuat untuk menyimpan foto resep hasil upload
├── src/
│   ├── middleware/
│   │   └── auth.js        # Middleware optionalAuth & requireAuth (JWT)
│   ├── routes/
│   │   ├── auth.js        # Endpoint register, login, dan profil user
│   │   ├── recipes.js     # Endpoint CRUD resep, filter, & toggle favorit
│   │   └── shoppingList.js# Endpoint daftar belanja (single & bulk)
│   ├── db.js              # Inisialisasi SQLite, skema tabel, & auto-seeder
│   └── server.js          # Entry point Express & konfigurasi Swagger UI
├── .env                   # Konfigurasi environment lokal
├── package.json
├── swagger.yaml           # Spesifikasi OpenAPI 3.0
├── Dockerfile
└── docker-compose.yml
```

---

## Cara Menjalankan (Local Development)

### 1. Prasyarat
* **Node.js v22.5 atau lebih baru** (dibutuhkan untuk modul native `node:sqlite` tanpa kompilasi C++).

### 2. Instalasi & Konfigurasi
Masuk ke direktori proyek dan instal dependensi:

```bash
cd resepku-backend
npm install
```

Buat file `.env` di root folder (atau sesuaikan nilai default-nya):

```env
PORT=3000
JWT_SECRET=resepku_weekend_secret_key_2026
```

### 3. Jalankan Server
```bash
# Mode development (auto-restart saat file berubah)
npm run dev

# Mode production
npm start
```

Server akan berjalan di `http://localhost:3000`.

---

## Menjalankan dengan Docker (Opsional)

> **Catatan:** Pastikan `Dockerfile` menggunakan image `node:22-alpine` atau lebih baru agar modul `node:sqlite` tersedia.

```bash
docker compose up -d --build
```

Folder `./data` dan `./uploads` otomatis di-mount sebagai volume persisten agar database dan foto tidak hilang saat container di-restart.

---

## Akun Demo & Data Awal (Auto-Seed)

Saat database masih kosong, server otomatis mengisi **5 resep Nusantara** beserta **1 akun demo** siap pakai:

* **Email:** `demo@resepku.app`
* **Password:** `password123`

*(Untuk mereset database ke kondisi awal, cukup hentikan server, hapus folder `data/`, lalu jalankan ulang server).*

---

## Dokumentasi API & Testing (Swagger / Bruno)

### Akses via Browser (Swagger UI)
Buka **`http://localhost:3000/api-docs`** saat server aktif.
1. Jalankan endpoint `POST /api/auth/login` menggunakan kredensial demo untuk mendapatkan `token`.
2. Klik tombol **Authorize** di kanan atas halaman Swagger, masukkan token tersebut, lalu uji seluruh endpoint langsung dari browser.

### Import ke Bruno
1. Buka aplikasi **Bruno** → **Import Collection** → pilih **OpenAPI V3 Spec**.
2. Pilih file `swagger.yaml` dari root proyek ini.
3. Aktifkan environment `http://localhost:3000` di pojok kanan atas Bruno.

---

## Ringkasan Endpoint API

### System & Auth
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/health` | - | Cek status server |
| `POST` | `/api/auth/register` | - | Registrasi akun baru (`name`, `email`, `password`) |
| `POST` | `/api/auth/login` | - | Login dan dapatkan JWT token |
| `GET` | `/api/auth/me` | Bearer | Ambil profil pengguna yang sedang login |

### Recipes & Favorites
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/recipes` | Opsional | List resep (query: `?search=`, `?category=`, `?maxCookTime=`) |
| `GET` | `/api/recipes/:id` | Opsional | Detail lengkap resep beserta array `ingredients` dan `steps` |
| `POST` | `/api/recipes` | Bearer | Buat resep baru (`multipart/form-data`, field file: `image`) |
| `PUT` | `/api/recipes/:id` | Bearer | Edit resep buatan sendiri (`multipart/form-data`) |
| `DELETE` | `/api/recipes/:id` | Bearer | Hapus resep buatan sendiri |
| `POST` | `/api/recipes/:id/favorite` | Bearer | Toggle status favorit resep |
| `GET` | `/api/recipes/favorites/list` | Bearer | Ambil semua resep favorit pengguna |

### Shopping List
| Method | Endpoint | Auth | Deskripsi |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/shopping-list` | Bearer | Ambil daftar belanja (urut item belum dicentang di atas) |
| `POST` | `/api/shopping-list` | Bearer | Tambah 1 item atau *bulk array* (`{ "items": [...] }`) |
| `PATCH` | `/api/shopping-list/:id/toggle` | Bearer | Toggle status centang item |
| `DELETE` | `/api/shopping-list/checked` | Bearer | Hapus semua item yang sudah dicentang |
| `DELETE` | `/api/shopping-list/:id` | Bearer | Hapus satu item belanja |

---

## Koneksi dari Mobile Client

Gunakan Base URL berikut saat menghubungkan aplikasi mobile ke server lokal:

* **Android Emulator:** `http://10.0.2.2:3000/api`
* **iOS Simulator:** `http://localhost:3000/api`
* **Perangkat Fisik (Wi-Fi yang sama):** `http://<IP-LOKAL-KOMPUTER>:3000/api`