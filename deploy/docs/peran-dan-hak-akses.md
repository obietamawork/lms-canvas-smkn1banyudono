# Peran dan hak akses

Canvas membedakan dua hal: **peran di tingkat akun** (siapa yang mengurus sekolah) dan **peran di dalam satu mapel** (apa yang dilakukan seseorang di mapel itu). Satu orang boleh punya peran berbeda di mapel berbeda, misalnya guru di mapel A dan siswa di mapel B.

Tabel di bawah diambil dari pengaturan peran yang aktif di sistem ini.

## Ringkasan peran

| Peran | Dipakai oleh | Ruang lingkup |
|---|---|---|
| **Admin Akun** (AccountAdmin) | Admin sekolah / pengelola LMS | Seluruh sekolah |
| **Guru** (Teacher) | Guru pengampu mapel | Mapel tempat ia didaftarkan |
| **Asisten Guru** (TA) | Guru pendamping, asisten | Mapel tempat ia didaftarkan |
| **Desainer** (Designer) | Penyusun materi tanpa hak menilai | Mapel tempat ia didaftarkan |
| **Siswa** (Student) | Siswa | Mapel tempat ia didaftarkan |
| **Pengamat** (Observer) | Orang tua / wali (opsional) | Hanya melihat siswa yang dikaitkan dengannya |

## Matriks kemampuan

Y = boleh, tanda hubung = tidak boleh.

| Kemampuan | Admin | Guru | Asisten | Desainer | Siswa | Pengamat |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Membuat, mengubah, menghapus akun pengguna | Y | - | - | - | - | - |
| Impor akun massal (CSV / Impor Data Sekolah) | Y | - | - | - | - | - |
| Mengubah pengaturan, tema, sub-akun | Y | - | - | - | - | - |
| Masuk sebagai pengguna lain (untuk membantu) | Y | - | - | - | - | - |
| Membuat mapel baru | Y | - (*) | - | - | - | - |
| Menambah/mengeluarkan siswa dari mapel | Y | Y | Y | Y | - | - |
| Membuat tugas, modul, halaman, kuis | Y | Y | Y | Y | - | - |
| Mengunggah file mapel | Y | Y | Y | Y | - | - |
| Memberi dan mengubah nilai | Y | Y | Y | - | - | - |
| Melihat semua nilai di mapel | Y | Y | Y | - | - | - |
| Memoderasi diskusi | Y | Y | Y | Y | - | - |
| Mengelola kalender | Y | Y | Y | Y | - | - |
| Menulis di diskusi | Y | Y | Y | Y | Y | - |
| Mengirim pesan | Y | Y | Y | Y | Y | - |
| Mengumpulkan tugas dan melihat nilai sendiri | - | - | - | - | Y | - |
| Melihat daftar orang di mapel | Y | Y | Y | Y | Y | - |

(*) Pada pengaturan awal guru **tidak** bisa membuat mapel sendiri. Admin yang membuat mapel dan mendaftarkan guru sebagai pengampu. Lihat [panduan admin](panduan-admin.md), bagian "Mengizinkan guru membuat mapel", bila Anda ingin mengubahnya.

## Aturan praktis

- Beri akses **seminimal yang dibutuhkan**. Admin hanya untuk pengelola LMS (satu atau dua orang). Guru tidak perlu menjadi admin untuk mengelola mapelnya.
- Siswa hanya melihat mapel yang sudah **diterbitkan** dan tempat ia terdaftar.
- Mapel adalah milik guru yang mengampunya. Template tidak mengunci apa pun dan tidak ikut berubah bila template disunting kemudian.
- Hapus akun hanya untuk akun yang salah buat. Untuk siswa yang pindah atau lulus, **nonaktifkan** pendaftarannya agar riwayat nilai tetap ada.

## Siapa mengerjakan apa

| Kebutuhan | Hubungi |
|---|---|
| Lupa password | Admin (lihat catatan email di [panduan admin](panduan-admin.md)) |
| Siswa belum muncul di mapel | Guru pengampu, atau admin |
| Mapel baru, atau guru baru | Admin |
| Nilai keliru | Guru pengampu |
| LMS tidak bisa dibuka | Admin, lalu pengelola server |
