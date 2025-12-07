**RESPONSI 2 PRAKTIKUM PEMROGRAMAN MOBILE**

**Identitas**
* Nama: Dyah Ghaniya Putri
* NIM: H1D023022
* Shift Baru: F
* Shift Asal: A

---

## Deskripsi Proyek

Aplikasi ini merupakan sistem CRUD buku berbasis Flutter yang terhubung dengan REST API Laravel menggunakan autentikasi token. Pengguna dapat melakukan registrasi, login, kemudian mengelola data buku yang meliputi tambah, lihat, ubah, dan hapus data.

---

## Fitur Aplikasi

* Register akun
* Login dengan token
* Logout
* Menampilkan daftar buku
* Menambahkan buku
* Mengedit buku
* Menghapus buku

---

## Spesifikasi API (Laravel)

Endpoint utama yang digunakan aplikasi adalah sebagai berikut:

• **POST /api/register** — registrasi pengguna baru
• **POST /api/login** — login dan menghasilkan token autentikasi
• **POST /api/logout** — logout dengan Authorization Bearer Token
• **GET /api/books** — menampilkan daftar buku milik user yang login
• **POST /api/books** — menambahkan buku baru
• **PUT /api/books/{id}** — mengubah data buku berdasarkan ID
• **DELETE /api/books/{id}** — menghapus buku berdasarkan ID

---

## Penjelasan Backend (Laravel)

Berikut penjelasan bagian penting tanpa menyalin seluruh kode:

**Migration — create_books_table.php**
Mendefinisikan tabel `books` dengan field: id, judul, penulis, harga, dan `user_id` sebagai relasi ke tabel users.

**Model — Book.php**
Mengatur field yang dapat diisi (`fillable`) dan mendefinisikan relasi `belongsTo` terhadap model User.

**Controller — AuthController.php**

* `register()` → membuat akun dan menyimpan ke tabel users
* `login()` → validasi email & password, lalu menghasilkan token Sanctum
* `logout()` → menghapus token aktif

**Controller — BookController.php**

* `index()` → menampilkan buku berdasarkan user login
* `store()` → menambahkan buku baru
* `update()` → memperbarui data buku
* `destroy()` → menghapus buku berdasarkan ID

**routes/api.php**
Register dan login tidak memakai middleware. Semua endpoint CRUD buku menggunakan `auth:sanctum` agar hanya dapat diakses oleh pengguna yang sudah login.

---

## Penjelasan Frontend (Flutter)

Berikut ringkasan penjelasan fungsi inti tanpa mencantumkan seluruh isi kode:

**main.dart**
Inisialisasi Provider `AuthProvider` dan `BookProvider`, lalu menentukan navigasi awal berdasarkan ada/tidaknya token login.

**api_service.dart**
Berisi fungsi HTTP untuk GET, POST, PUT, DELETE ke Laravel API menggunakan Base URL serta Authorization Bearer Token.

**auth_provider.dart**

* `register()` → mengirim data ke endpoint register
* `login()` → menerima token dan menyimpan ke SharedPreferences
* `logout()` → menghapus token dan mengembalikan ke halaman login

**book_provider.dart**

* `loadBooks()` → mengambil daftar buku
* `addBook()` → menambah data buku
* `updateBook()` → memperbarui data buku
* `deleteBook()` → menghapus buku

**login_screen.dart & register_screen.dart**
Halaman untuk autentikasi pengguna.

**home_screen.dart**
Menampilkan daftar buku menggunakan ListView, tombol navigasi ke form tambah/edit buku, dan menu logout.

**add_edit_book_screen.dart**
Digunakan baik untuk tambah maupun edit buku, dilengkapi validasi input.

---

## Demo Aplikasi

![Demo Aplikasi](demo-responsi-2-mobile.gif)

---
