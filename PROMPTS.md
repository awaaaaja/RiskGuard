# PROMPTS.md — Prompt Siap Eksekusi per Modul (untuk OpenCode/Claude Code)

Gunakan prompt di bawah **satu per satu, berurutan**. Setiap prompt sudah menyertakan instruksi untuk mengikuti alur `[READ]→[THINKING]→[BUILD]→[EKSEKUSI]→[REVIEW]→[PERBAIKI JIKA ADA SALAH DAN MANTAPKAN]` dari `AGENTS.md`. Jangan jalankan prompt berikutnya sebelum prompt sebelumnya dinyatakan selesai (Definition of Done terpenuhi).

---

## PROMPT 0 — Bootstrap Proyek

```
Baca PRD.md dan AGENTS.md di root proyek ini secara menyeluruh sebelum mulai.

Ikuti alur [READ]→[THINKING]→[BUILD]→[EKSEKUSI]→[REVIEW]→[PERBAIKI JIKA ADA SALAH DAN MANTAPKAN]
untuk setiap langkah di bawah.

Tugas:
1. Inisialisasi struktur folder persis seperti bagian 4 di AGENTS.md.
2. Setup frontend: Vue 3 + TypeScript + Vite + Tailwind CSS + Pinia + Vue Router.
3. Setup stats-service: Python FastAPI project dengan struktur folder sesuai AGENTS.md,
   requirements.txt berisi fastapi, uvicorn, statsmodels, scikit-learn, pandas, numpy, pydantic.
4. Setup file konfigurasi environment (.env.example) untuk kedua service:
   Supabase URL/anon key, Google OAuth client ID, Google Sheets API credentials,
   Google Drive API credentials.
5. Setup README.md singkat cara menjalankan kedua service secara lokal.

Jangan implementasi logic bisnis apapun di prompt ini — murni scaffolding.
Jalankan `npm run dev` (frontend) dan `uvicorn app.main:app --reload` (backend) untuk
memverifikasi kedua service benar-benar bisa start tanpa error sebelum melapor selesai.
```

---

## PROMPT 1 — Skema Database Supabase & RLS

```
Ikuti alur kerja AGENTS.md. Baca ERD di PRD.md bagian 5 sebelum mulai.

Tugas:
1. Buat migration SQL di supabase/migrations/ untuk tabel:
   responden, respon_survei, beban_kerja, aktivitas_fisik, pola_konsumsi,
   antropometri, hasil_analisis, peneliti.
   Setiap tabel (kecuali peneliti) tambahkan kolom `data_source` bertipe enum
   ('sintetis', 'primer') default 'primer'.
2. Buat RLS policy:
   - Responden hanya bisa INSERT/SELECT baris miliknya sendiri (match google_account_id
     dengan auth.uid()/auth.jwt()).
   - Role 'peneliti' (disimpan di tabel peneliti atau custom claim) bisa SELECT semua data,
     tapi TIDAK bisa mengubah data responden lain kecuali untuk keperluan data cleaning
     (butuh policy UPDATE terbatas dengan audit log sederhana).
3. Tulis test manual (query SQL) yang membuktikan: user A tidak bisa SELECT data user B,
   tapi role peneliti bisa.

Acceptance criteria (cek di tahap REVIEW):
- Semua tabel punya foreign key survei_id yang benar sesuai ERD.
- RLS aktif di SEMUA tabel (tidak ada yang public read/write tanpa policy).
- Kolom data_source ada dan default-nya benar.
Jalankan migration ini nyata ke instance Supabase (lokal atau project dev) dan verifikasi
lewat Supabase Studio/SQL editor bahwa struktur tabel & RLS sesuai sebelum melapor selesai.
```

---

## PROMPT 2 — Autentikasi Google & Role Responden/Peneliti

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. Implementasi login Google via Supabase Auth di frontend (lib/supabase.ts + composable
   useAuth.ts).
2. Setelah login, cek apakah google_account_id ada di tabel `peneliti` → set role 'peneliti',
   kalau tidak → role 'responden' (auto-create row di tabel responden kalau belum ada).
3. Buat route guard Vue Router: halaman dashboard peneliti hanya bisa diakses role peneliti,
   halaman form survei hanya untuk role responden (peneliti tetap boleh lihat, tapi diarahkan
   ke dashboard secara default).
4. UI: halaman login minimal, tombol "Login dengan Google" saja, penjelasan singkat kenapa
   perlu login (transparansi, bukan sekadar tempel tombol OAuth).

EKSEKUSI: jalankan login benar-benar via akun Google test, verifikasi row ter-create dengan
benar di Supabase, dan role-based redirect bekerja. Uji juga: user yang belum consent tidak
bisa langsung akses form (harus lewat halaman informed consent dulu — lihat Prompt 3).
```

---

## PROMPT 3 — Informed Consent & Data Demografi

```
Ikuti alur kerja AGENTS.md, terapkan standar UI/UX bagian 5.

Tugas:
1. Halaman Informed Consent: teks persetujuan riset ringkas (bisa placeholder teks formal
   yang nanti diisi peneliti), tombol "Setuju, Lanjutkan" dan "Tidak Setuju, Keluar".
   Simpan consent=true ke respon_survei sebelum lanjut.
2. Step form Data Demografi (nama/inisial, usia, jenis kelamin, fakultas/prodi,
   jabatan fungsional, masa kerja tahun, status kepegawaian) sebagai step 1 dari 5.
3. Terapkan pattern multi-step yang akan dipakai di semua step berikutnya:
   - Pinia store `surveyStore` menyimpan progress & jawaban tiap step.
   - Autosave ke localStorage setiap perubahan field (debounce 500ms).
   - Progress bar "Langkah 1 dari 5" di header.
   - Transisi halus antar step (Vue <Transition>).

REVIEW: pastikan alur ini terasa cepat dan tidak membosankan (bagian 5 AGENTS.md) — cek
waktu tempuh manual mengisi step ini, target di bawah 2 menit untuk step demografi.
```

---

## PROMPT 4 — Modul Skoring: NASA-TLX

```
Ikuti alur kerja AGENTS.md. Baca rumus NASA-TLX di PRD.md bagian 4.1 dan pastikan
implementasi sesuai instrumen resmi Hart & Staveland (1988): 6 subskala 0-100
(Mental, Physical, Temporal, Performance, Effort, Frustration) + pairwise weighting
(15 perbandingan berpasangan) untuk Weighted Workload.

Tugas:
1. Buat fungsi murni di frontend/src/lib/scoring/nasaTlx.ts:
   - hitung raw score per subskala
   - hitung pairwise weight dari 15 perbandingan
   - hitung Weighted Workload Score = Σ(skor × bobot) / 15
   - kategorisasi: Rendah (<40), Sedang (40-70), Tinggi (>70) [gunakan cutoff standar
     literatur NASA-TLX, sesuaikan jika PRD/pembimbing menentukan cutoff berbeda]
2. Tulis unit test (Vitest) dengan minimal 3 skenario nyata (beban rendah, sedang, tinggi)
   memakai angka yang masuk akal, verifikasi hasil kategori benar.
3. Buat komponen UI NasaTlxForm.vue: 6 slider subskala (satu per layar/card sesuai
   standar UI di AGENTS.md bagian 5) + tahap pairwise comparison sebagai step terpisah.

EKSEKUSI: jalankan unit test nyata (bukan asumsi), pastikan semuanya pass. Render komponen
dan isi manual sekali untuk verifikasi visual & UX flow.
```

---

## PROMPT 5 — Modul Skoring: IPAQ-SF

```
Ikuti alur kerja AGENTS.md. Baca rumus IPAQ-Short Form (Craig et al., 2003) resmi.

Tugas:
1. Buat frontend/src/lib/scoring/ipaq.ts:
   - MET-menit/minggu = MET aktivitas × durasi(menit) × frekuensi(hari), per domain
     (kerja, transport, rumah tangga, waktu luang), dijumlah jadi total.
   - Gunakan nilai MET standar resmi IPAQ (jalan kaki 3.3, aktivitas sedang 4.0,
     aktivitas berat 8.0 — cross-check ke dokumen scoring resmi IPAQ, jangan menebak).
   - Kategorisasi Rendah/Sedang/Tinggi sesuai panduan resmi IPAQ scoring protocol.
2. Unit test dengan 3 skenario realistis (dosen sedentari, dosen aktif ringan, dosen aktif).
3. Komponen IpaqForm.vue: form per domain, satu domain per layar, input durasi & frekuensi
   dengan validasi masuk akal (durasi tidak boleh >24 jam/hari, dst).

EKSEKUSI: jalankan test nyata, cek angka MET-menit/minggu hasil perhitungan terhadap
contoh kasus di dokumen resmi IPAQ untuk memastikan formula benar sebelum lanjut.
```

---

## PROMPT 6 — Modul Skoring: SQ-FFQ & Antropometri

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. frontend/src/lib/scoring/sqffq.ts: frekuensi × porsi × kandungan gizi per item pangan
   → total energi (kkal) & makronutrien (karbohidrat/protein/lemak, gram) per hari,
   dibanding AKG. Siapkan tabel referensi kandungan gizi bahan pangan umum Indonesia
   sebagai data statis (JSON) — jangan hardcode di dalam komponen.
2. frontend/src/lib/scoring/anthropometry.ts:
   - IMT = BB(kg) / (TB(m))^2
   - Obesitas sentral biner: lingkar pinggang >90cm (pria) / >80cm (wanita) → true/false
3. Komponen SqFfqForm.vue (per kelompok pangan, satu kelompok per layar) dan
   AnthropometryForm.vue (input TB/BB dengan IMT ter-hitung live, input lingkar pinggang).
4. Unit test untuk kedua modul dengan skenario nyata.

EKSEKUSI: jalankan test, verifikasi kalkulasi IMT dan status obesitas sentral benar untuk
beberapa kasus tepi (persis di cutoff 90/80cm).
```

---

## PROMPT 7 — Integrasi Submit & Skoring Server-Side

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. Saat user klik "Submit" di step terakhir: jalankan seluruh fungsi skoring
   (NASA-TLX, IPAQ, SQ-FFQ, Antropometri) di client, lalu kirim raw + hasil skor ke
   Supabase (insert ke tabel-tabel terkait, data_source='primer').
2. Tambahkan validasi server-side (Supabase Edge Function atau RLS check) yang
   memverifikasi ulang minimal satu perhitungan kritis (status obesitas sentral) di
   server — jangan percaya penuh hasil hitung client untuk data yang menentukan
   variabel dependen riset.
3. Halaman hasil pribadi responden: tampilkan ringkasan skor (kategori beban kerja,
   aktivitas fisik, status obesitas sentral) dengan bahasa edukatif, EKSPLISIT
   menyatakan "ini bukan diagnosis medis, konsultasikan ke tenaga kesehatan".
4. Halaman terima kasih dengan opsi share/kembali ke beranda.

EKSEKUSI: lakukan submit end-to-end nyata dari form kosong sampai data masuk Supabase,
verifikasi lewat Supabase Studio bahwa semua tabel terisi benar dan konsisten.
```

---

## PROMPT 8 — Generator Dataset Sintetis-Bootstrap

```
Ikuti alur kerja AGENTS.md. Baca PRD.md bagian 4.4 soal strategi bootstrap.

Tugas:
1. Buat stats-service/app/services/synthetic_data.py yang men-generate dataset
   responden sintetis (n=150-200) dengan distribusi yang DI-ANCHOR ke statistik
   dari literatur nyata (bukan random uniform sembarang):
   - Cari & catat sebagai komentar kode sumber referensi yang dipakai untuk
     menentukan mean/SD tiap variabel (prevalensi obesitas sentral pada tenaga
     pendidik/kesehatan Indonesia, distribusi skor NASA-TLX dan IPAQ dari studi
     validasi bahasa Indonesia yang tersedia).
   - Bangkitkan variabel dengan korelasi yang masuk akal secara epidemiologis
     (beban kerja tinggi berkorelasi lemah-sedang dengan aktivitas fisik rendah,
     dst — bukan variabel independen satu sama lain secara acak total).
   - Tandai semua baris data_source='sintetis'.
2. Insert dataset ini ke Supabase (seed.sql atau script Python) supaya dashboard
   peneliti punya data untuk didemokan dari hari pertama.
3. Tulis dokumentasi singkat di comment/README bagian ini yang menjelaskan asumsi
   dan sumber kalibrasi yang dipakai, supaya peneliti bisa mengevaluasi validitasnya.

EKSEKUSI: generate dataset nyata, jalankan describe/summary statistics (pandas) dan
verifikasi distribusi masuk akal (tidak ada IMT negatif, tidak ada lingkar pinggang
500cm, dst) sebelum insert ke database.
```

---

## PROMPT 9 — Microservice Statistik: Regresi Logistik Bertahap

```
Ikuti alur kerja AGENTS.md. Baca metode statistik di PRD.md bagian 4.2, ikuti persis.

Tugas:
1. stats-service/app/services/logistic_regression.py:
   - Fungsi uji univariat/bivariat tiap variabel independen (skor beban kerja,
     skor aktivitas fisik, skor asupan energi) terhadap obesitas_sentral (biner),
     pakai statsmodels.
   - Seleksi variabel dengan p<0.25 masuk model multivariat (metode Hosmer-Lemeshow).
   - Model multivariat final: hitung OR (exp(coef)), CI 95%, p-value per variabel.
   - Hosmer-Lemeshow goodness of fit test.
   - Nagelkerke R².
2. Endpoint POST /analyze/logistic di routers/regression.py: ambil data dari Supabase
   (client Python: supabase-py), jalankan analisis, return JSON terstruktur berisi
   semua output di atas + metadata (n_sampel, data_source breakdown sintetis vs primer).
3. Simpan hasil analisis ke tabel hasil_analisis di Supabase setiap kali dijalankan.

EKSEKUSI: jalankan endpoint ini nyata dengan dataset sintetis dari Prompt 8, verifikasi
angka OR/CI/p-value masuk akal secara statistik (bandingkan manual dengan output
statsmodels summary di notebook/script terpisah untuk sanity check) sebelum melapor selesai.
```

---

## PROMPT 10 — Endpoint ML Pendukung

```
Ikuti alur kerja AGENTS.md. Baca prinsip konsistensi ML-vs-regresi di PRD.md bagian 4.3
dan AGENTS.md bagian 2 poin 1 — WAJIB dipatuhi.

Tugas (bisa dipecah jadi sub-sesi per endpoint jika perlu, tetap satu siklus penuh
READ-PERBAIKI per endpoint):

1. POST /predict — pakai model regresi logistik yang SAMA dari Prompt 9 (load ulang
   koefisien tersimpan, bukan model terpisah), input skor 3 variabel independen,
   output probabilitas risiko + kategori.
2. GET /feature-importance — turunkan dari koefisien OR terstandardisasi model yang sama,
   bukan algoritma importance terpisah (mis. jangan pakai Random Forest importance).
3. POST /simulate — terima nilai hipotetis 3 variabel dari slider what-if di frontend,
   re-kalkulasi probabilitas dari persamaan regresi yang sudah di-fit.
4. POST /cluster — K-Means pada kombinasi 3 variabel independen (skor ternormalisasi),
   tentukan k optimal via elbow method (jalankan k=2..6, pilih otomatis atau expose
   grafik elbow ke frontend untuk peneliti pilih manual), beri label deskriptif
   otomatis per cluster (mis. berdasar centroid: "Beban Tinggi + Aktivitas Rendah").
5. POST /anomaly-detect — Z-score pada TB/BB/lingkar pinggang, flag |z|>3 sebagai anomali
   untuk data cleaning, JANGAN otomatis hapus data — hanya flag untuk review manual peneliti.

EKSEKUSI setiap endpoint dengan data sintetis nyata dari Prompt 8, verifikasi output
masuk akal sebelum lanjut ke endpoint berikutnya.
```

---

## PROMPT 11 — Dashboard Peneliti

```
Ikuti alur kerja AGENTS.md, standar UI bagian 5 (data-dense tapi rapi, bukan wall of text).

Tugas:
1. Halaman dashboard utama: card metrik ringkas (total responden, breakdown primer vs
   sintetis, distribusi kategori risiko) + realtime update (Supabase subscription).
2. Panel "Jalankan Analisis": tombol trigger POST /analyze/logistic, tampilkan hasil
   sebagai tabel akademik (variabel | OR | CI 95% | p-value) + indikator Hosmer-Lemeshow
   & Nagelkerke R² + forest plot OR (pakai library chart, mis. Chart.js/D3 via Vue wrapper).
3. Panel ML: tab terpisah untuk prediksi/simulator what-if (slider interaktif),
   feature importance (bar chart), clustering (scatter plot berwarna per cluster + elbow
   chart), anomaly detection (tabel data yang di-flag dengan tombol review/dismiss).
4. Panel Data Mentah: tabel semua responden dengan filter (fakultas, kategori risiko,
   data_source), pagination, kemampuan lihat detail per responden.
5. Tombol Export: CSV, dan trigger sinkron ke Google Sheets (Prompt 12).

EKSEKUSI: jalankan dashboard nyata terhadap data sintetis, verifikasi semua panel
menampilkan data benar dan tidak ada state kosong/error yang tidak ditangani.
```

---

## PROMPT 12 — Sinkronisasi Google Sheets & Export Google Drive

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. integrations/google-sheets-sync: fungsi yang menarik seluruh data dari Supabase
   (tabel gabungan responden+skor) dan menulis ke Google Sheet peneliti (satu arah,
   Supabase → Sheet, on-demand via tombol di dashboard), memakai Sheets API v4.
   Pastikan sheet punya tab terpisah: Responden, RawSurvei, SkorTerhitung, HasilAnalisis
   (sesuai catatan desain PRD bagian 3).
2. integrations/google-drive-export: generate laporan PDF hasil analisis (tabel regresi
   + grafik) dan upload ke folder Drive milik peneliti, return link.
3. Tombol di dashboard: "Sinkron ke Sheets" dan "Export Laporan PDF ke Drive".

EKSEKUSI: jalankan sinkron nyata ke Google Sheet test dan verifikasi data yang masuk
sesuai dan terpisah rapi per tab. Verifikasi PDF hasil export bisa dibuka dan datanya benar.
```

---

## PROMPT 13 — Hardening & Testing End-to-End

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. Review ulang seluruh RLS policy — coba akses lintas-user secara nyata dan pastikan gagal.
2. Validasi input di semua form (batas usia, batas TB/BB masuk akal, dst) baik di client
   maupun server.
3. Test end-to-end alur penuh: responden baru login → isi survei → submit → peneliti
   login → jalankan analisis → export.
4. Cek performa: waktu response endpoint /analyze/logistic dengan n=200 data,
   pastikan di bawah beberapa detik (bukan menit).
5. Cek UI/UX sekali lagi terhadap AGENTS.md bagian 5 — apakah alur responden benar-benar
   terasa di bawah 12 menit untuk pengguna baru yang belum pernah lihat form ini.

REVIEW & PERBAIKI semua temuan sebelum lanjut ke deployment.
```

---

## PROMPT 14 — Deployment

```
Ikuti alur kerja AGENTS.md.

Tugas:
1. Deploy frontend ke Vercel/Netlify, hubungkan environment variable production.
2. Deploy stats-service ke Render/Railway, pastikan CORS mengizinkan domain frontend.
3. Verifikasi Supabase project production terpisah dari dev (atau environment jelas).
4. Buat dokumen serah terima singkat: URL live, cara login sebagai peneliti, cara
   menjalankan sinkron Sheets manual, kontak untuk maintenance.

EKSEKUSI: buka URL production nyata, jalankan alur responden dan peneliti end-to-end
di lingkungan production sebelum menyatakan proyek selesai.
```

---

## Catatan Penggunaan

- Jalankan prompt secara berurutan lewat OpenCode/Claude Code, satu prompt = satu sesi kerja.
- Jika suatu prompt gagal di tahap `[EKSEKUSI]`, jangan lanjut — perbaiki di tahap
  `[PERBAIKI JIKA ADA SALAH DAN MANTAPKAN]` sampai benar-benar jalan sebelum ke prompt berikutnya.
- Semua prompt merujuk balik ke `PRD.md` dan `AGENTS.md` sebagai sumber kebenaran — kalau ada
  konflik antara prompt ini dan PRD, PRD yang menang, dan prompt ini perlu direvisi.
