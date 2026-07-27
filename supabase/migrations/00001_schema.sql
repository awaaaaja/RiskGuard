-- ============================================================
-- RiskGuard Dosen — Skema Database & Row Level Security
-- Migration: 00001_schema
-- ============================================================

-- ------------------------
-- 1. ENUM & EXTENSIONS
-- ------------------------
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DO $$ BEGIN
  CREATE TYPE data_source_type AS ENUM ('sintetis', 'primer');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

-- ------------------------
-- 2. TABEL: peneliti  (dibuat duluan sebelum fungsi is_peneliti)
-- ------------------------
CREATE TABLE IF NOT EXISTS public.peneliti (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  nama        TEXT NOT NULL,
  nip         TEXT,
  created_at  TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 3. TABEL: responden
-- ------------------------
CREATE TABLE IF NOT EXISTS public.responden (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  google_account_id     TEXT,
  nama                  TEXT,
  usia                  INT CHECK (usia >= 17 AND usia <= 100),
  jenis_kelamin         TEXT CHECK (jenis_kelamin IN ('L', 'P')),
  fakultas              TEXT,
  prodi                 TEXT,
  jabatan_fungsional    TEXT,
  masa_kerja            INT CHECK (masa_kerja >= 0),
  status_kepegawaian    TEXT,
  data_source           data_source_type NOT NULL DEFAULT 'primer',
  created_at            TIMESTAMPTZ DEFAULT now(),
  updated_at            TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 4. TABEL: respon_survei
-- ------------------------
CREATE TABLE IF NOT EXISTS public.respon_survei (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  responden_id      UUID REFERENCES public.responden(id) ON DELETE CASCADE NOT NULL,
  informed_consent  BOOLEAN DEFAULT false,
  consent_at        TIMESTAMPTZ,
  submitted         BOOLEAN DEFAULT false,
  submitted_at      TIMESTAMPTZ,
  data_source       data_source_type NOT NULL DEFAULT 'primer',
  created_at        TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 5. TABEL: beban_kerja
-- ------------------------
CREATE TABLE IF NOT EXISTS public.beban_kerja (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  survei_id         UUID REFERENCES public.respon_survei(id) ON DELETE CASCADE NOT NULL UNIQUE,
  mental_demand     INT CHECK (mental_demand >= 0 AND mental_demand <= 100),
  physical_demand   INT CHECK (physical_demand >= 0 AND physical_demand <= 100),
  temporal_demand   INT CHECK (temporal_demand >= 0 AND temporal_demand <= 100),
  performance       INT CHECK (performance >= 0 AND performance <= 100),
  effort            INT CHECK (effort >= 0 AND effort <= 100),
  frustration       INT CHECK (frustration >= 0 AND frustration <= 100),
  pairwise_weights  JSONB,
  weighted_workload NUMERIC,
  kategori          TEXT,
  data_source       data_source_type NOT NULL DEFAULT 'primer',
  created_at        TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 6. TABEL: aktivitas_fisik
-- ------------------------
CREATE TABLE IF NOT EXISTS public.aktivitas_fisik (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  survei_id         UUID REFERENCES public.respon_survei(id) ON DELETE CASCADE NOT NULL UNIQUE,
  met_kerja         NUMERIC CHECK (met_kerja >= 0),
  met_transport     NUMERIC CHECK (met_transport >= 0),
  met_rumah_tangga  NUMERIC CHECK (met_rumah_tangga >= 0),
  met_waktu_luang   NUMERIC CHECK (met_waktu_luang >= 0),
  met_total         NUMERIC CHECK (met_total >= 0),
  kategori          TEXT,
  data_source       data_source_type NOT NULL DEFAULT 'primer',
  created_at        TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 7. TABEL: pola_konsumsi
-- ------------------------
CREATE TABLE IF NOT EXISTS public.pola_konsumsi (
  id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  survei_id               UUID REFERENCES public.respon_survei(id) ON DELETE CASCADE NOT NULL UNIQUE,
  total_energi_kkal       NUMERIC CHECK (total_energi_kkal >= 0),
  total_karbohidrat_gram  NUMERIC CHECK (total_karbohidrat_gram >= 0),
  total_protein_gram      NUMERIC CHECK (total_protein_gram >= 0),
  total_lemak_gram        NUMERIC CHECK (total_lemak_gram >= 0),
  data_source             data_source_type NOT NULL DEFAULT 'primer',
  created_at              TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 8. TABEL: antropometri
-- ------------------------
CREATE TABLE IF NOT EXISTS public.antropometri (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  survei_id             UUID REFERENCES public.respon_survei(id) ON DELETE CASCADE NOT NULL UNIQUE,
  tinggi_badan_cm       NUMERIC CHECK (tinggi_badan_cm > 0 AND tinggi_badan_cm < 300),
  berat_badan_kg        NUMERIC CHECK (berat_badan_kg > 0 AND berat_badan_kg < 500),
  imt                   NUMERIC CHECK (imt > 0),
  lingkar_pinggang_cm   NUMERIC CHECK (lingkar_pinggang_cm > 0),
  obesitas_sentral      BOOLEAN,
  data_source           data_source_type NOT NULL DEFAULT 'primer',
  created_at            TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 9. TABEL: hasil_analisis
-- ------------------------
CREATE TABLE IF NOT EXISTS public.hasil_analisis (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  peneliti_user_id      UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  type                  TEXT NOT NULL,
  params                JSONB,
  result                JSONB NOT NULL,
  n_sampel              INT CHECK (n_sampel >= 0),
  data_source_breakdown JSONB,
  data_source           data_source_type NOT NULL DEFAULT 'primer',
  created_at            TIMESTAMPTZ DEFAULT now()
);

-- ------------------------
-- 10. INDEXES
-- ------------------------
CREATE INDEX IF NOT EXISTS idx_responden_user_id ON public.responden(user_id);
CREATE INDEX IF NOT EXISTS idx_responden_data_source ON public.responden(data_source);
CREATE INDEX IF NOT EXISTS idx_respon_survei_responden ON public.respon_survei(responden_id);
CREATE INDEX IF NOT EXISTS idx_beban_kerja_survei ON public.beban_kerja(survei_id);
CREATE INDEX IF NOT EXISTS idx_aktivitas_fisik_survei ON public.aktivitas_fisik(survei_id);
CREATE INDEX IF NOT EXISTS idx_pola_konsumsi_survei ON public.pola_konsumsi(survei_id);
CREATE INDEX IF NOT EXISTS idx_antropometri_survei ON public.antropometri(survei_id);
CREATE INDEX IF NOT EXISTS idx_hasil_analisis_type ON public.hasil_analisis(type);

-- ------------------------
-- 11. HELPER FUNCTION: is_peneliti()
--     (dibuat SETELAH tabel peneliti)
-- ------------------------
CREATE OR REPLACE FUNCTION public.is_peneliti()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.peneliti WHERE user_id = auth.uid()
  );
$$;

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================

-- ---- peneliti ----
ALTER TABLE public.peneliti ENABLE ROW LEVEL SECURITY;

CREATE POLICY peneliti_select_own_or_all ON public.peneliti
  FOR SELECT
  USING (user_id = auth.uid() OR public.is_peneliti());

CREATE POLICY peneliti_insert_service ON public.peneliti
  FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

CREATE POLICY peneliti_update_service ON public.peneliti
  FOR UPDATE
  USING (auth.role() = 'service_role');

CREATE POLICY peneliti_delete_service ON public.peneliti
  FOR DELETE
  USING (auth.role() = 'service_role');

-- ---- responden ----
ALTER TABLE public.responden ENABLE ROW LEVEL SECURITY;

CREATE POLICY responden_insert_own ON public.responden
  FOR INSERT
  WITH CHECK (user_id = auth.uid());

CREATE POLICY responden_select_own_or_peneliti ON public.responden
  FOR SELECT
  USING (user_id = auth.uid() OR public.is_peneliti());

CREATE POLICY responden_update_own_or_peneliti ON public.responden
  FOR UPDATE
  USING (user_id = auth.uid() OR public.is_peneliti())
  WITH CHECK (user_id = auth.uid() OR public.is_peneliti());

-- ---- respon_survei ----
ALTER TABLE public.respon_survei ENABLE ROW LEVEL SECURITY;

CREATE POLICY respon_survei_insert_own ON public.respon_survei
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.responden
      WHERE id = responden_id AND user_id = auth.uid()
    )
  );

CREATE POLICY respon_survei_select_own_or_peneliti ON public.respon_survei
  FOR SELECT
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.responden
      WHERE id = responden_id AND user_id = auth.uid()
    )
  );

CREATE POLICY respon_survei_update_own_or_peneliti ON public.respon_survei
  FOR UPDATE
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.responden
      WHERE id = responden_id AND user_id = auth.uid()
    )
  );

-- ---- beban_kerja ----
ALTER TABLE public.beban_kerja ENABLE ROW LEVEL SECURITY;

CREATE POLICY beban_kerja_insert_own ON public.beban_kerja
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY beban_kerja_select_own_or_peneliti ON public.beban_kerja
  FOR SELECT
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY beban_kerja_update_own_or_peneliti ON public.beban_kerja
  FOR UPDATE
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

-- ---- aktivitas_fisik ----
ALTER TABLE public.aktivitas_fisik ENABLE ROW LEVEL SECURITY;

CREATE POLICY aktivitas_fisik_insert_own ON public.aktivitas_fisik
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY aktivitas_fisik_select_own_or_peneliti ON public.aktivitas_fisik
  FOR SELECT
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY aktivitas_fisik_update_own_or_peneliti ON public.aktivitas_fisik
  FOR UPDATE
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

-- ---- pola_konsumsi ----
ALTER TABLE public.pola_konsumsi ENABLE ROW LEVEL SECURITY;

CREATE POLICY pola_konsumsi_insert_own ON public.pola_konsumsi
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY pola_konsumsi_select_own_or_peneliti ON public.pola_konsumsi
  FOR SELECT
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY pola_konsumsi_update_own_or_peneliti ON public.pola_konsumsi
  FOR UPDATE
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

-- ---- antropometri ----
ALTER TABLE public.antropometri ENABLE ROW LEVEL SECURITY;

CREATE POLICY antropometri_insert_own ON public.antropometri
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY antropometri_select_own_or_peneliti ON public.antropometri
  FOR SELECT
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

CREATE POLICY antropometri_update_own_or_peneliti ON public.antropometri
  FOR UPDATE
  USING (
    public.is_peneliti() OR
    EXISTS (
      SELECT 1 FROM public.respon_survei rs
      JOIN public.responden r ON r.id = rs.responden_id
      WHERE rs.id = survei_id AND r.user_id = auth.uid()
    )
  );

-- ---- hasil_analisis ----
ALTER TABLE public.hasil_analisis ENABLE ROW LEVEL SECURITY;

CREATE POLICY hasil_analisis_select_peneliti ON public.hasil_analisis
  FOR SELECT
  USING (public.is_peneliti());

CREATE POLICY hasil_analisis_insert_peneliti ON public.hasil_analisis
  FOR INSERT
  WITH CHECK (public.is_peneliti());

CREATE POLICY hasil_analisis_delete_peneliti ON public.hasil_analisis
  FOR DELETE
  USING (public.is_peneliti());
