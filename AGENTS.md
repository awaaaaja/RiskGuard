# AGENTS.md — Aturan Kerja Agent untuk Proyek RiskGuard Dosen

Dokumen ini adalah kontrak kerja untuk AI coding agent (OpenCode/Claude Code) yang membangun proyek ini. **Wajib dibaca dan diikuti persis di setiap sesi kerja.** Acuan kebutuhan produk ada di `PRD.md` — jangan menyimpang dari sana tanpa konfirmasi eksplisit ke user.

---

## 1. Alur Kerja Wajib (Stage-Gated, Tidak Boleh Dilompati)

Setiap unit pekerjaan (fitur, modul, halaman, endpoint) **wajib** melewati 6 tahap berurutan. Dilarang lompat ke `[BUILD]` tanpa menyelesaikan `[THINKING]`. Dilarang lanjut ke fitur berikutnya sebelum `[PERBAIKI JIKA ADA SALAH DAN MANTAPKAN]` selesai untuk fitur saat ini.

```
[READ]      → Baca ulang PRD.md bagian relevan + kode/skema yang sudah ada.
              Jangan asumsi, verifikasi struktur folder & file existing dulu.

[THINKING]  → Tulis rencana singkat: apa yang akan dibangun, kenapa pendekatan ini,
              file apa saja yang akan disentuh, ketergantungan apa yang dibutuhkan.
              Jika ada ambiguitas terhadap PRD, nyatakan asumsi secara eksplisit.

[BUILD]     → Implementasi kode sesuai rencana. Ikuti struktur folder & konvensi
              di bagian 4. Tulis kode production-ready, bukan placeholder/TODO
              kosong kecuali memang scope-nya di luar tahap ini.

[EKSEKUSI]  → Jalankan kode/test secara nyata (bukan asumsi "harusnya jalan").
              Untuk frontend: build & cek console error. Untuk backend: jalankan
              request test nyata (curl/pytest) ke endpoint. Untuk model ML/statistik:
              jalankan dengan data sampel nyata dan cek output masuk akal secara
              statistik (bukan NaN, bukan angka mustahil seperti OR negatif).

[REVIEW]    → Cek hasil eksekusi terhadap kriteria PRD & acceptance criteria di
              PROMPTS.md untuk modul ini. Cek juga: apakah desain UI sesuai
              prinsip "pro max" (bagian 5), apakah alur user tidak membosankan,
              apakah keamanan (RLS, validasi input) sudah benar.

[PERBAIKI JIKA ADA SALAH DAN MANTAPKAN] → Perbaiki semua temuan REVIEW.
              Setelah fix, ulangi EKSEKUSI singkat untuk verifikasi fix benar-benar
              menyelesaikan masalah (bukan cuma menghilangkan gejala). Baru setelah
              ini dianggap "selesai" dan boleh lanjut ke unit kerja berikutnya.
```

**Aturan tambahan:**
- Setiap kali menyelesaikan satu tahap, **nyatakan secara eksplisit** tahap mana yang sedang dikerjakan di output (mis. `[BUILD] Membuat komponen NasaTlxForm.vue`), supaya progress bisa diaudit.
- Jangan gabungkan beberapa fitur besar dalam satu siklus `[READ]→[PERBAIKI]`. Satu siklus = satu unit kerja yang jelas batasnya (lihat pemecahan modul di `PROMPTS.md`).
- Jika di tahap `[EKSEKUSI]` ditemukan bahwa rencana `[THINKING]` ternyata salah asumsi, kembali ke `[THINKING]`, jangan tambal di `[BUILD]`.

---

## 2. Prinsip Metodologis yang Tidak Boleh Dilanggar

Ini bukan preferensi, ini syarat validitas akademik dari PRD — agent dilarang mengubahnya tanpa izin eksplisit user:

1. **Regresi logistik adalah metode inferensial utama.** Semua fitur ML (K-Means, anomaly detection, prediksi) harus **konsisten** dengan model regresi yang sama, bukan model terpisah yang bisa memberi hasil kontradiktif.
2. **Statistik inferensial (p-value, CI 95%, Hosmer-Lemeshow) wajib dihitung dengan `statsmodels` di Python**, bukan diimplementasikan manual di JavaScript.
3. **Instrumen wajib versi standar tervalidasi**: NASA-TLX, IPAQ-SF, SQ-FFQ, cutoff lingkar pinggang WHO Asia-Pasifik (pria >90cm, wanita >80cm). Jangan menyederhanakan skoring demi "kemudahan implementasi" — ikuti formula resmi tiap instrumen persis.
4. **Data sintetis-bootstrap dan data primer riil harus dipisah secara eksplisit** (kolom `data_source`) di setiap layer — database, API response, dan UI. Jangan pernah mencampur tanpa label.

---

## 3. Tech Stack Wajib (Tidak Boleh Diganti Tanpa Konfirmasi)

- Frontend: **Vue 3 + TypeScript + Vite + Tailwind CSS + Pinia**
- Database & Auth: **Supabase** (Postgres + Auth + Storage + RLS + Realtime)
- Statistik & ML: **Python FastAPI + statsmodels + scikit-learn + pandas + numpy**
- Sinkronisasi audit: **Google Sheets API v4**
- Penyimpanan laporan: **Google Drive API**
- Hosting: Vercel/Netlify (frontend), Render/Railway (microservice Python)

Jangan menambahkan library besar baru (state management lain, UI kit lain, ORM lain) tanpa alasan kuat yang dicatat di `[THINKING]`.

---

## 4. Struktur Folder (Wajib Diikuti)

```
riskguard-dosen/
├── frontend/                      # Vue 3 app
│   ├── src/
│   │   ├── components/
│   │   │   ├── forms/              # NasaTlxForm.vue, IpaqForm.vue, dst
│   │   │   ├── dashboard/          # panel peneliti
│   │   │   └── shared/
│   │   ├── views/                  # halaman (routes)
│   │   ├── stores/                 # Pinia stores
│   │   ├── composables/
│   │   ├── lib/
│   │   │   ├── supabase.ts
│   │   │   └── scoring/            # fungsi skoring NASA-TLX, IPAQ, SQ-FFQ
│   │   ├── router/
│   │   └── types/
│   └── ...
├── stats-service/                  # Python FastAPI
│   ├── app/
│   │   ├── main.py
│   │   ├── routers/
│   │   │   ├── regression.py       # /analyze/logistic
│   │   │   ├── predict.py          # /predict
│   │   │   ├── clustering.py       # /cluster
│   │   │   └── anomaly.py          # /anomaly-detect
│   │   ├── services/
│   │   │   ├── logistic_regression.py
│   │   │   ├── scoring_reference.py
│   │   │   └── synthetic_data.py   # bootstrap dataset generator
│   │   ├── models/                 # Pydantic schemas
│   │   └── core/config.py
│   ├── tests/
│   └── requirements.txt
├── supabase/
│   ├── migrations/                 # SQL schema, RLS policies
│   └── seed.sql                    # data sintetis-bootstrap
├── integrations/
│   ├── google-sheets-sync.ts       # atau python, sesuai posisi cron
│   └── google-drive-export.ts
├── PRD.md
├── AGENTS.md
└── PROMPTS.md
```

---

## 5. Standar UI/UX ("Pro Max", Wajib Dicek di Setiap `[REVIEW]`)

- **Bukan template generik.** Tidak boleh terlihat seperti default Tailwind starter (biru #3B82F6 + abu-abu polos). Tentukan palet & tipografi khas di awal (rujuk skill `frontend-design`) dan konsisten di seluruh app.
- **Satu subskala/domain per layar** di form responden — dilarang membuat satu halaman panjang berisi seluruh instrumen sekaligus.
- **Progress indicator selalu terlihat** (step X dari Y).
- **Transisi halus** antar step (Vue `<Transition>`), bukan reload/lompat kasar.
- **Autosave** tiap step ke localStorage atau Supabase draft row.
- **Waktu pengisian total ditarget 8–12 menit** — kalau prototipe form terasa lebih lama dari itu saat dites, itu temuan valid untuk `[REVIEW]`.
- **Dashboard peneliti**: metrik ringkas di atas (card), tabel detail + forest plot OR di bawah, bukan wall of text angka.
- **Mobile-first** — banyak dosen mengisi dari HP, bukan hanya desktop.

---

## 6. Definition of Done per Modul

Sebuah modul dianggap selesai hanya jika:
1. Kode sudah dieksekusi nyata dan hasilnya diverifikasi (bukan "seharusnya berfungsi").
2. Untuk modul statistik/ML: output diuji dengan data sampel nyata (sintetis-bootstrap di fase awal) dan angkanya masuk akal secara statistik (p-value 0–1, OR positif, CI tidak terbalik, dsb).
3. UI modul sudah dicek terhadap bagian 5 di atas.
4. Tidak ada console error / warning kritis.
5. RLS/validasi input untuk modul yang menyentuh data sudah diverifikasi (coba akses data milik user lain harus gagal).

---

## 7. Urutan Pembangunan (High-Level, Detail Prompt per Tahap ada di PROMPTS.md)

1. Setup project & skema Supabase (termasuk RLS)
2. Auth Google (Supabase Auth) + role responden/peneliti
3. Modul skoring (NASA-TLX, IPAQ-SF, SQ-FFQ, Antropometri) — logic murni dulu, sebelum UI
4. Form multi-step responden (UI/UX pro max)
5. Generator dataset sintetis-bootstrap (Python, terkalibrasi literatur)
6. Microservice statistik (FastAPI + statsmodels): regresi logistik univariat → multivariat
7. Endpoint ML pendukung: prediksi, feature importance, simulator what-if, clustering, anomaly detection
8. Dashboard peneliti (realtime, tabel analisis, panel ML)
9. Sinkronisasi Google Sheets & export Google Drive
10. Hardening: keamanan, performa, testing end-to-end
11. Deployment (Vercel/Netlify + Render/Railway) + dokumentasi serah terima

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
