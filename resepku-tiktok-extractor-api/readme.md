# TikTok Transcript & Caption Extractor API

REST API berbasis **FastAPI** dan **yt-dlp** untuk mengekstrak caption deskripsi, transkrip ucapan (subtitle / *auto-caption*), metadata video, serta komentar teratas dari tautan video TikTok dalam format JSON.

---

## Fitur Utama

* **Ekstraksi Caption Utuh:** Mengambil teks deskripsi postingan beserta seluruh hashtag secara lengkap.
* **Transkrip Bersih Otomatis:** Mengunduh file subtitle `.vtt` dan membersihkannya dari *timestamp* maupun tag formatting menjadi teks paragraf siap pakai.
* **Prioritas Bahasa Indonesia:** Otomatis memilih track subtitle Bahasa Indonesia (`ind-ID` / `id-ID`) jika tersedia, beralih (*fallback*) ke bahasa lain yang tersedia apabila tidak ada, atau mengembalikan string kosong (`""`) jika video tidak memiliki subtitle.
* **Opsi Komentar Teratas:** Mendukung pengambilan hingga 10 komentar teratas/disematkan (*pinned comments*) melalui parameter `include_comments`.
* **Stabilitas Koneksi CDN TikTok:** Memaksa koneksi IPv4 (`source_address: 0.0.0.0`) dan menggunakan stack TLS standar Python (tanpa `curl_cffi`) untuk menghindari *timeout* IPv6 maupun pemutusan *TLS handshake* dari Akamai/TikTok.
* **Isolasi & Auto-Cleanup:** Setiap *request* diproses di direktori sementara (`tempfile.TemporaryDirectory`) yang langsung dihapus setelah selesai sehingga aman untuk *concurrency* dan tidak membebani penyimpanan.

---

## Prasyarat

* **Python** 3.10 atau lebih baru
* **pip** dan **venv**

---

## Instalasi & Menjalankan Server

1. **Masuk ke direktori project dan buat virtual environment:**
   ```bash
   mkdir -p ~/tiktok-extractor-api && cd ~/tiktok-extractor-api
   python3 -m venv .venv
   source .venv/bin/activate
   ```

2. **Instal dependensi:**
   ```bash
   pip install --upgrade pip
   pip install fastapi uvicorn yt-dlp
   ```
   > **Catatan:** Jangan menginstal paket `curl_cffi` atau `yt-dlp[default]` di dalam environment ini agar `yt-dlp` tetap menggunakan stack TLS bawaan Python yang stabil saat mengakses endpoint TikTok.

3. **Jalankan server:**
   ```bash
   uvicorn main:app --host 0.0.0.0 --port 8000
   ```
   *(Tambahkan flag `--reload` jika sedang dalam tahap pengembangan).*

4. **Akses dokumentasi interaktif (Swagger UI):**
   Buka `http://localhost:8000/docs` di browser untuk menguji endpoint secara langsung.

---

## Dokumentasi API

### 1. Health Check
Memeriksa status kesiapan server.

* **Endpoint:** `GET /health`
* **Response (`200 OK`):**
  ```json
  {
    "status": "ok"
  }
  ```

---

### 2. Ekstrak Data Video (`POST`)
Direkomendasikan untuk integrasi aplikasi (mobile/web/backend) karena aman terhadap parameter URL TikTok yang panjang.

* **Endpoint:** `POST /api/tiktok/extract`
* **Headers:** `Content-Type: application/json`
* **Request Body:**
  ```json
  {
    "url": "[https://www.tiktok.com/@martinpraja/video/7337554344490831110](https://www.tiktok.com/@martinpraja/video/7337554344490831110)",
    "include_comments": false
  }
  ```
* **Contoh `curl`:**
  ```bash
  curl -X POST http://localhost:8000/api/tiktok/extract \
    -H "Content-Type: application/json" \
    -d '{
      "url": "[https://www.tiktok.com/@martinpraja/video/7337554344490831110](https://www.tiktok.com/@martinpraja/video/7337554344490831110)",
      "include_comments": true
    }'
  ```

---

### 3. Ekstrak Data Video (`GET`)
Praktis untuk pengujian cepat langsung dari *address bar* browser.

* **Endpoint:** `GET /api/tiktok/extract`
* **Query Parameters:**
  * `url` *(wajib)*: Tautan video TikTok (`tiktok.com`, `vt.tiktok.com`, atau `vm.tiktok.com`).
  * `include_comments` *(opsional, default: `false`)*: Sertakan komentar teratas (`true` / `false`).
* **Contoh Request:**
  ```text
  http://localhost:8000/api/tiktok/extract?url=[https://www.tiktok.com/@martinpraja/video/7337554344490831110&include_comments=false](https://www.tiktok.com/@martinpraja/video/7337554344490831110&include_comments=false)
  ```

---

## Struktur Response JSON

Contoh respons sukses (`200 OK`):

```json
{
  "success": true,
  "data": {
    "id": "7337554344490831110",
    "url": "[https://www.tiktok.com/@martinpraja/video/7337554344490831110](https://www.tiktok.com/@martinpraja/video/7337554344490831110)",
    "author": {
      "username": "martinpraja",
      "name": "Martin Praja"
    },
    "caption": "Resep Ayam Madu Ala Chinese Resto🍯 #ayammadu #Resepayam #chinesefood",
    "duration": 58,
    "transcript": "Teks transkrip hasil pembersihan VTT...",
    "transcript_language": "ind-ID",
    "available_subtitle_langs": [
      "eng-US",
      "ind-ID"
    ],
    "transcripts_by_lang": {
      "eng-US": "English transcript text...",
      "ind-ID": "Teks transkrip hasil pembersihan VTT..."
    },
    "has_subtitle": true,
    "comments": [
      {
        "author": "Martin Praja",
        "text": "Bahan marinasi: 500gr paha ayam fillet...",
        "likes": 1240
      }
    ]
  }
}
```

### Penjelasan Field

| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `string` | ID unik video TikTok. |
| `url` | `string` | URL kanonik video TikTok. |
| `author.username` | `string \| null` | Handle/ID akun kreator. |
| `author.name` | `string \| null` | Nama tampilan kreator. |
| `caption` | `string` | Teks deskripsi lengkap postingan beserta hashtag. |
| `duration` | `number \| null` | Durasi video dalam detik. |
| `transcript` | `string` | Transkrip utama (prioritas Bahasa Indonesia, *fallback* ke bahasa lain yang tersedia, atau `""` jika kosong). |
| `transcript_language` | `string \| null` | Kode bahasa yang dipilih untuk `transcript`, atau `null` jika tidak ada subtitle. |
| `available_subtitle_langs` | `string[]` | Daftar seluruh kode bahasa subtitle/auto-caption yang tersedia di server TikTok. |
| `transcripts_by_lang` | `object` | Peta seluruh transkrip berdasarkan kode bahasanya. |
| `has_subtitle` | `boolean` | Bernilai `true` jika minimal satu track subtitle berhasil diekstrak. |
| `comments` | `array` | Daftar komentar teratas (hanya muncul jika `include_comments=true`). |

---

## Kode Error HTTP

* **`400 Bad Request`:** URL yang dikirim bukan berasal dari domain `tiktok.com`.
* **`502 Bad Gateway`:** `yt-dlp` gagal mengambil data dari TikTok (video privat, dihapus, atau dibatasi wilayah).
* **`500 Internal Server Error`:** Kesalahan internal saat pemrosesan data.

---

## Catatan Teknis

* **Video Tanpa Auto-Caption (*Hardcoded Subtitle*):** Jika kreator menempelkan teks langsung ke dalam gambar video tanpa mengaktifkan fitur *auto-caption* TikTok, TikTok tidak menyediakan file `.vtt`. Pada kondisi ini, `has_subtitle` akan bernilai `false` dan `transcript` mengembalikan `""`.
* **Pembaruan `yt-dlp`:** TikTok secara berkala memperbarui struktur halaman dan API-nya. Jika ekstraksi mulai gagal, perbarui `yt-dlp` di dalam virtual environment:
  ```bash
  source .venv/bin/activate
  pip install -U yt-dlp
  ```