# 🎓 Lapor Kampus

**Lapor Kampus** merupakan aplikasi mobile berbasis Flutter yang dirancang untuk mempermudah proses penyampaian, pengelolaan, dan tindak lanjut laporan di lingkungan kampus. Aplikasi ini menjadi sarana komunikasi antara mahasiswa dan pihak administrasi kampus dalam melaporkan berbagai permasalahan, seperti kerusakan fasilitas, kebersihan, keamanan, maupun permasalahan lainnya.

Melalui aplikasi ini, mahasiswa dapat menyampaikan laporan secara langsung dengan melampirkan foto sebagai bukti pendukung serta memantau perkembangan status laporan. Di sisi lain, admin memiliki akses untuk mengelola laporan, memberikan tanggapan, dan memperbarui status penanganan.

Dengan dukungan **Firebase dan sinkronisasi data secara realtime**, setiap laporan maupun tanggapan dapat diperbarui dan ditampilkan secara langsung sehingga proses pelaporan menjadi lebih transparan, terstruktur, dan efisien.

## Owner Information

1. Luthfiah Amanda Putri (231401125)
2. Novrendy Dwikana (231401134)

- Nama Kelompok: Calon Rektor
- Class: B (2024)

## ✨ Fitur Aplikasi

### 👨‍🎓 Mahasiswa

- **Autentikasi Pengguna:** Registrasi dan login dengan validasi NIM unik, username, dan password. Sesi pengguna tersimpan sehingga tidak perlu login berulang kali.
- **Dashboard Mahasiswa:** Menampilkan sapaan personal, ringkasan statistik laporan, menu navigasi cepat, dan daftar laporan terbaru.
- **Buat Laporan:** Mahasiswa dapat membuat laporan dengan mengisi fakultas/program studi, lokasi, kategori, deskripsi, serta melampirkan foto melalui kamera atau galeri.
- **Laporan Saya:** Menampilkan seluruh laporan yang pernah dibuat dengan filter berdasarkan status *Semua*, *Terkirim*, dan *Ditanggapi*, termasuk jumlah laporan pada setiap kategori.
- **Detail Laporan:** Menampilkan informasi lengkap laporan, foto pendukung, tanggapan admin, serta riwayat perubahan status.
- **Profil Pengguna:** Menampilkan informasi akun mahasiswa dan menyediakan fitur logout.

### 👨‍💻 Admin

- **Dashboard Admin:** Menampilkan ringkasan statistik laporan dan daftar laporan yang membutuhkan tindak lanjut.
- **Manajemen Laporan:** Melihat seluruh laporan yang dikirimkan mahasiswa beserta informasi pelapornya.
- **Tanggapan Laporan:** Memberikan respons terhadap laporan mahasiswa.
- **Manajemen Status:** Memperbarui status laporan sesuai perkembangan penanganan.

### ⚙️ Fitur Umum

- **Realtime Data Synchronization:** Perubahan data, termasuk tanggapan dan status laporan, diperbarui secara realtime menggunakan Cloud Firestore.
- **Role-Based Access Control:** Pengaturan hak akses berdasarkan peran pengguna (mahasiswa dan admin) menggunakan Firebase Authentication dan Firestore Security Rules.
- **Modern Interface:** Menggunakan font Poppins dengan desain antarmuka yang konsisten dan splash screen.

## 🛠️ Teknologi yang Digunakan

**Flutter** : Framework pengembangan aplikasi mobile 
**Dart** : Bahasa pemrograman
**Provider** : State management
**Firebase Authentication** : Autentikasi dan pengelolaan sesi pengguna
**Cloud Firestore** : Database NoSQL dengan sinkronisasi realtime
**image_picker** : Mengambil foto melalui kamera atau galeri

## 🎯 Tujuan Pengembangan

Lapor Kampus dikembangkan untuk menghadirkan sistem pelaporan digital yang memudahkan mahasiswa dalam menyampaikan permasalahan di lingkungan kampus sekaligus membantu pihak admin dalam mengelola dan menindaklanjuti setiap laporan secara lebih sistematis.

Aplikasi ini diharapkan dapat meningkatkan efektivitas komunikasi, transparansi penanganan laporan, dan kualitas pelayanan di lingkungan kampus.

## Screenshot Tampilan Aplikasi 

<img width="1920" height="1080" alt="Untitled design" src="https://github.com/user-attachments/assets/89796c83-8990-44aa-8258-419a7ef6f34e" />
