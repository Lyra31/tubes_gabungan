# Design Specification: Splash Screen OutfitKu (Android-First)

Dokumen ini mendefinisikan spesifikasi desain visual dan alur navigasi untuk halaman awal aplikasi **OutfitKu** agar tampil bersih, modern, dan identik dengan mockup referensi **1. Splash Screen** saat dijalankan di Android.

---

## 1. Alur Navigasi (App Launch Flow)

Halaman **Onboarding** (yang sebelumnya menampilkan teks *"Temukan Padu Padan Terbaik untukmu"* dan tombol *"Mulai Sekarang"*) **dihapus dari alur awal**.

```text
[Buka Aplikasi] ──▶ [SplashScreen (2.5 detik, Fade + Slide)] ──▶ [Cek Token Login]
                                                                    ├── Sudah Login ──▶ [MainShell (Beranda)]
                                                                    └── Belum Login ──▶ [LoginPage]
```

* **Durasi Tampil:** `2500 ms` (2.5 detik) dengan animasi masuk `FadeTransition` + `SlideTransition` (`1000 ms`, `Curves.easeOutCubic`).
* **Transisi Keluar:** `FadeTransition` (`450 ms`) otomatis tanpa perlu menekan tombol apa pun.

---

## 2. Palet Warna (Color Tokens)

| Elemen | Hex Code | Keterangan |
|---|---|---|
| **Background Utama** | `#FFF8F2` | Warm Ivory Cream (lembut di mata) |
| **Wave Blob Kanan Atas** | `#FAD9C4` | Soft Peach (opacity `0.75`) |
| **Wave Blob Bawah (Lapisan 1)** | `#FCE5D5` | Light Peach Wave (opacity `0.90`) |
| **Wave Blob Bawah (Lapisan 2)** | `#F7CEB4` | Warm Peach Accent (opacity `0.55`) |
| **Ikon Hanger & Judul** | `#183456` | Deep Navy |
| **Subtitle Brand** | `#3A4B61` | Muted Navy |
| **Sparkle Stars** | `#D99A73` | Warm Terracotta |

---

## 3. Struktur Layout & Proporsi Layar (Android Responsive)

Menggunakan `Scaffold` full-screen (`MediaQuery` responsif) dengan susunan `Stack`:

### Layer 1: Latar Belakang Organik (`CustomPainter`)
1. **Sudut Kanan Atas:** Gelombang organik melengkung lembut dari sisi atas-tengah menuju sisi kanan layar (`#FAD9C4`).
2. **Bagian Bawah Layar:** Dua lapis gelombang organik (*double wavy hill*) setinggi ±28% dari tinggi layar untuk menjadi alas visual rak pakaian.

### Layer 2: Konten Utama (`SafeArea` → `Column`)
* **`Spacer(flex: 2)`** — Ruang napas atas agar proporsional di semua ukuran layar Android (status bar aman).
* **Logo Hanger + Sparkles:**
  * Di kiri atas hanger terdapat **2 ikon bintang 4-sudut (sparkle)** ukuran `22dp` dan `12dp` berwarna `#D99A73`.
  * **Ikon Hanger Minimalis** (`CustomPainter` atau SVG garis bersih tanpa kotak card):
    * Lebar: `118dp`, Tinggi: `58dp`
    * Warna garis: `#183456`, ketebalan `3.8dp`, ujung membulat (`StrokeCap.round`, `StrokeJoin.round`).
* **`SizedBox(height: 16)`**
* **Tipografi Brand:**
  * **Judul `"OutfitKu"`:** `42sp`, `FontWeight.w800`, `letterSpacing: -0.8`, warna `#183456`.
  * **`SizedBox(height: 6)`**
  * **Subtitle `"Your Style, Your Combination"`:** `15sp`, `FontWeight.w500`, `letterSpacing: 0.2`, warna `#3A4B61`.
* **`Spacer(flex: 1)`**
* **Ilustrasi Rak Pakaian Realistis (Tanpa Card/Kotak):**
  * Menggunakan aset gambar PNG yang sudah tersedia di proyek: `assets/images/outfitku_clothing_rack.png`
  * Isi visual rak: Rak besi minimalis berisi **blazer beige**, **kaos garis biru-putih**, **sweater/cardigan cream**, dan **celana panjang hitam** tergantung rapi dengan hanger kayu.
  * Ukuran: `width: MediaQuery.of(context).size.width * 0.88`, tinggi maksimal `34%` dari tinggi layar (`BoxFit.contain`), menyatu langsung di atas gelombang peach bawah.
* **`SizedBox(height: 24)`** — Batas bawah aman (*no button, no extra text*).

---

## 4. Rencana Implementasi File

1. **Aset Gambar:**
   * Gunakan `tubes_gabungan/assets/images/outfitku_clothing_rack.png` (pastikan sudah terdaftar di `tubes_gabungan/pubspec.yaml`).
2. **Widget & Halaman:**
   * Perbarui `tubes_gabungan/lib/presentation/pages/splash_screen.dart` sesuai spesifikasi Layer 1 & Layer 2 di atas.
   * Ubah tujuan navigasi otomatis dari `OnboardingPage()` menjadi pengecekan sesi auth → `MainShell` atau `LoginPage`.
3. **Verifikasi Android:**
   * Pastikan tidak ada `RenderFlex overflow` pada layar Android kecil (`360x640`) maupun layar modern (`412x915`), serta status bar menggunakan ikon gelap (`SystemUiOverlayStyle.dark`) agar kontras di atas background `#FFF8F2`.
