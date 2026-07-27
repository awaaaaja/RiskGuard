# PRD — Sistem Riset & Prediksi Risiko Obesitas Sentral pada Dosen/Tenaga Pendidik

**Judul kerja:** RiskGuard Dosen (working title, bisa diganti)
**Versi:** 1.0
**Status:** Final — siap eksekusi

---

## 1. Latar Belakang & Tujuan

Aplikasi ini adalah alat riset sekaligus produk digital untuk mengukur pengaruh **Beban Kerja (NASA-TLX)**, **Aktivitas Fisik (IPAQ-SF)**, dan **Pola Konsumsi (SQ-FFQ)** terhadap **risiko Obesitas Sentral** pada populasi dosen/tenaga pendidik. Landasan metodologis mengikuti keputusan final yang sudah ditetapkan sebelumnya (regresi logistik biner bertahap sebagai tulang punggung ilmiah, ML/AI sebagai lapisan pendukung eksploratif).

**Tujuan produk:**
1. Menyediakan alur pengisian survei yang **cepat, tidak membosankan**, untuk responden umum (dosen/tendik).
2. Menyediakan **dashboard analisis komprehensif** untuk peneliti — tabel hasil regresi logistik lengkap (OR, CI 95%, p-value, Hosmer-Lemeshow, Nagelkerke R²) plus panel ML eksploratif.
3. Menjadi alat **pengumpulan data riset yang valid secara akademik** (dapat dilampirkan di skripsi/tesis/jurnal) sekaligus **produk aplikasi yang nyata jalan** (bukan prototipe kosong) — model ML dilatih dengan data nyata/realistis, bukan angka isapan jempol.

**Prinsip non-negosiasi (dari keputusan final sebelumnya):**
- Regresi logistik = metode inferensial utama. ML/AI (K-Means, anomaly detection, prediksi) = lapisan tambahan yang **konsisten** dengan model regresi, tidak kontradiktif.
- Instrumen wajib pakai versi standar tervalidasi: NASA-TLX, IPAQ-SF, SQ-FFQ, cutoff lingkar pinggang WHO Asia-Pasifik (pria >90cm, wanita >80cm).

---

## 2. Tech Stack Final (Update)

| Layer | Pilihan | Alasan |
|---|---|---|
| Frontend | **Vue 3 + TypeScript + Vite + Tailwind CSS + Pinia** | Sesuai preferensi stack yang sudah familiar (konsisten dengan Absensi-liqo), reactive & ringan, cocok untuk form multi-step yang smooth |
| UI Component base | **Headless UI (Vue) / Radix-Vue** + desain kustom (bukan template generik) | Supaya tetap fleksibel untuk desain "pro max" tanpa terlihat template |
| Backend utama (app logic, CRUD, auth) | **Supabase** (Postgres + Auth + Storage + Row Level Security + Realtime) | Robust, real database (bukan Sheets sebagai source of truth), native Google OAuth, realtime subscription cocok untuk dashboard peneliti live-update, RLS penting untuk isolasi data responden vs peneliti |
| Layanan komputasi statistik & ML | **Python FastAPI + statsmodels + scikit-learn + pandas + numpy** | Regresi logistik akademik butuh presisi numerik (p-value, CI 95%, Hosmer-Lemeshow) — wajib statsmodels, bukan implementasi JS manual |
| Sinkronisasi transparansi data | **Google Sheets API v4** (Supabase → Sheet, satu arah, terjadwal/on-demand) | Memenuhi kebutuhan awal: data mentah bisa diaudit manual oleh pembimbing tanpa akses ke database |
| Penyimpanan file/laporan | **Google Drive API** | Menyimpan export PDF laporan analisis, CSV dataset, backup |
| Autentikasi | **Supabase Auth + Google OAuth Provider** | Satu login Google untuk seluruh scope (app + Sheets + Drive) |
| Hosting frontend | Vercel / Netlify | Auto-deploy dari GitHub |
| Hosting microservice Python | Render / Railway (free tier cukup untuk skala riset) | Ringan, tidak butuh traffic tinggi |
| Version control | GitHub | Standar |

**Kenapa Supabase menggantikan Sheets sebagai database utama:** Sheets tetap dipakai (sesuai permintaan), tapi hanya sebagai **lapisan transparansi/audit**, bukan database operasional. Melatih model ML dan menjalankan regresi logistik berulang kali langsung dari Sheets API lambat dan rawan rate-limit. Supabase (Postgres) jadi source of truth yang cepat, punya RLS untuk keamanan data responden, dan tetap bisa disinkronkan ke Sheet kapan saja untuk audit manual.

---

## 3. Dua Mode Pengguna

### Mode A — Responden (User Biasa)
Alur singkat, tidak membosankan, progress bar jelas, autosave tiap langkah (tidak hilang kalau device disconnect):

```
1. Landing page (penjelasan singkat riset + tombol "Mulai")
2. Login Google (OAuth, minimal friction)
3. Informed Consent (ringkas, jelas, tombol Setuju/Tidak Setuju)
4. Step 1/5 — Data Demografi
5. Step 2/5 — Beban Kerja (NASA-TLX, 6 subskala + pairwise)
6. Step 3/5 — Aktivitas Fisik (IPAQ-SF, per domain)
7. Step 4/5 — Pola Konsumsi (SQ-FFQ, per kelompok pangan)
8. Step 5/5 — Antropometri (TB/BB otomatis hitung IMT, lingkar pinggang)
9. Submit → skoring otomatis → hasil pribadi (feedback edukatif, BUKAN diagnosis medis)
10. Halaman terima kasih + opsi lihat ringkasan risiko pribadi
```

**Target waktu pengisian: 8–12 menit.** Setiap step maksimal menampilkan 1 subskala/domain per layar (bukan long-form scroll panjang) untuk mengurangi drop-off.

### Mode B — Peneliti/Admin
```
1. Login Google (akun peneliti, role-gated via Supabase RLS)
2. Dashboard ringkasan real-time (n responden masuk, distribusi demografi)
3. Panel "Jalankan Analisis"
   → tarik seluruh data terbaru dari Supabase
   → jalankan regresi logistik univariat → multivariat (p<0.25 seleksi)
   → tabel hasil: OR (Exp B), CI 95%, p-value, Hosmer-Lemeshow, Nagelkerke R²
4. Panel ML eksploratif: prediksi risiko, feature importance, simulator what-if,
   clustering K-Means, deteksi anomali data
5. Panel Data Mentah: tabel semua responden, filter, edit/hapus (data cleaning)
6. Export: CSV, PDF laporan analisis siap lampiran skripsi, sinkron ke Google Sheet & Drive
```

---

## 4. Fitur Detail

### 4.1 Skoring Otomatis (real-time, saat submit)
- **NASA-TLX**: 6 subskala (Mental, Physical, Temporal, Performance, Effort, Frustration) skala 0–100 → Weighted Workload = Σ(skor × bobot pairwise) ÷ 15 → kategori Rendah/Sedang/Tinggi.
- **IPAQ-SF**: MET-menit/minggu per domain (kerja, transport, rumah tangga, waktu luang), dijumlah total → kategori sesuai panduan resmi IPAQ (Rendah/Sedang/Tinggi).
- **SQ-FFQ**: frekuensi × porsi × kandungan gizi per item pangan → total energi (kkal) & makronutrien/hari, dibandingkan AKG.
- **Antropometri**: IMT otomatis dari TB/BB; status obesitas sentral biner dari cutoff WHO Asia-Pasifik.

### 4.2 Analisis Statistik (Peneliti)
- Uji univariat/bivariat tiap variabel independen → variabel p<0.25 masuk model multivariat.
- Output lengkap: OR, CI 95%, p-value, Hosmer-Lemeshow goodness of fit, Nagelkerke R².
- Tabel hasil format akademik (siap copy ke BAB IV skripsi/jurnal).

### 4.3 Panel ML (eksploratif, konsisten dengan model regresi)
| Fitur | Metode | Catatan |
|---|---|---|
| Prediksi risiko real-time | Model regresi logistik yang sama, expose `/predict` | Bukan model ML terpisah |
| Feature importance | Koefisien OR terstandardisasi | Bukan Random Forest importance terpisah |
| Simulator what-if | Slider re-kalkulasi dari persamaan regresi | Untuk pembahasan BAB IV |
| Clustering profil risiko | K-Means, k ditentukan elbow method | Label otomatis: mis. "Beban Tinggi + Aktivitas Rendah" |
| Deteksi anomali | Z-score pada TB/BB/lingkar pinggang | Bagian data cleaning sebelum analisis |

### 4.4 Data Real & Training Model (Wajib Nyata, Bukan Dummy Kosong)
Karena model butuh dilatih dengan data yang **realistis**, dan data primer riil baru terkumpul seiring responden mengisi form, strategi bootstrap:
1. **Fase bootstrap (sebelum N mencukupi):** bangun dataset sintetis terkalibrasi dari statistik publikasi ilmiah yang sudah ada (mis. studi prevalensi obesitas sentral pada tenaga pendidik/kesehatan Indonesia, distribusi NASA-TLX dan IPAQ dari studi validasi bahasa Indonesia) — bukan angka acak sembarang, tapi distribusi yang di-anchor ke rentang & proporsi yang dilaporkan di literatur. Model dilatih di data ini agar dashboard **berfungsi penuh dari hari pertama** (bukan kosong menunggu data).
2. **Fase produksi (N ≥ 30–50 responden nyata):** model otomatis retrain memakai data primer asli dari Supabase, dataset sintetis dinonaktifkan/ditandai terpisah agar tidak mencampur data riil dan simulasi dalam laporan akademik.
3. Setiap hasil analisis mencantumkan **n sampel dan sumber data** (sintetis-bootstrap vs primer) secara eksplisit di UI, supaya peneliti tidak salah lapor di skripsi.

### 4.5 UI/UX "Pro Max"
- Desain tidak generik/template — gunakan skill `frontend-design` untuk arah visual (tipografi distingtif, palet warna terarah, bukan default Tailwind biru-abu).
- Form multi-step dengan animasi transisi halus (Vue Transition), progress indicator jelas.
- Microcopy ramah, tidak kaku seperti form akademik biasa.
- Dashboard peneliti: layout data-dense tapi rapi (card metrik ringkas di atas, tabel detail di bawah, grafik OR sebagai forest plot).
- Mobile-responsive penuh (banyak dosen akan isi dari HP).
- Dark/light mode opsional (nice-to-have, bukan wajib rilis awal).

---

## 5. ERD (Ringkas — detail penuh ada di skema Supabase)

Entitas utama: `responden`, `respon_survei`, `beban_kerja`, `aktivitas_fisik`, `pola_konsumsi`, `antropometri`, `hasil_analisis`, `peneliti`.
Relasi & atribut mengikuti ERD yang sudah didefinisikan di dokumen keputusan awal — akan diimplementasikan sebagai tabel Postgres di Supabase dengan foreign key `survei_id`, plus kolom `data_source` (`sintetis` | `primer`) di setiap tabel untuk pemisahan fase bootstrap vs produksi (lihat 4.4).

---

## 6. Non-Functional Requirements
- **Keamanan:** RLS Supabase ketat — responden hanya bisa lihat data miliknya sendiri; peneliti (role khusus) bisa lihat agregat & data mentah sesuai izin.
- **Privasi:** nama disimpan sebagai inisial/opsional, informed consent wajib sebelum submit, sesuai kaidah etik penelitian.
- **Performa:** microservice statistik dipanggil on-demand (bukan tiap submit), hasil dashboard peneliti realtime via Supabase subscription.
- **Reliabilitas:** autosave progress form responden (localStorage/Supabase draft) supaya tidak hilang saat koneksi putus.
- **Audit trail:** sinkron ke Google Sheet on-demand supaya pembimbing bisa cek data mentah tanpa akses database.

---

## 7. Yang Perlu Dikonfirmasi Peneliti (sebelum data collection riil)
1. Institusi target (satu universitas atau multi-institusi)?
2. Target N responden minimal untuk model produksi (rekomendasi ≥30–50 sesuai rule of thumb regresi logistik: 10 kasus per prediktor)?
3. Siapa yang berperan sebagai role "Peneliti" di sistem (bisa lebih dari satu akun)?

---

*Dokumen ini adalah acuan tunggal (single source of truth) untuk AGENTS.md dan PROMPTS.md. Setiap perubahan scope harus diupdate di sini terlebih dahulu.*
