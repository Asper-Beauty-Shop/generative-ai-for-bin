
-- 1. PROFILES table
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name text,
  phone text,
  updated_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  UNIQUE (user_id)
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
  ON public.profiles FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can upsert own profile"
  ON public.profiles FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Admins can view all profiles"
  ON public.profiles FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(), 'admin'));

-- 2. BRANDS table
CREATE TABLE IF NOT EXISTS public.brands (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  description text,
  image_url text,
  logo_image_path text,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Brands are viewable by everyone"
  ON public.brands FOR SELECT TO anon, authenticated
  USING (true);

CREATE POLICY "Admins can manage brands"
  ON public.brands FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'))
  WITH CHECK (public.has_role(auth.uid(), 'admin'));

-- 3. CONCIERGE_PROFILES table
CREATE TABLE IF NOT EXISTS public.concierge_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  skin_concern text,
  skin_type text,
  recommended_routine jsonb,
  updated_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  UNIQUE (user_id)
);

ALTER TABLE public.concierge_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own concierge profile"
  ON public.concierge_profiles FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can upsert own concierge profile"
  ON public.concierge_profiles FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own concierge profile"
  ON public.concierge_profiles FOR UPDATE TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 4. TELEMETRY_EVENTS table
CREATE TABLE IF NOT EXISTS public.telemetry_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event text NOT NULL,
  source text,
  payload jsonb DEFAULT '{}'::jsonb,
  user_id uuid,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.telemetry_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can insert telemetry"
  ON public.telemetry_events FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Admins can view all telemetry"
  ON public.telemetry_events FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(), 'admin'));

-- 5. ADD MISSING COLUMNS TO PRODUCTS
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS handle text,
  ADD COLUMN IF NOT EXISTS title text,
  ADD COLUMN IF NOT EXISTS availability_status text DEFAULT 'in_stock',
  ADD COLUMN IF NOT EXISTS ai_persona_lead text,
  ADD COLUMN IF NOT EXISTS bestseller_rank integer DEFAULT 999,
  ADD COLUMN IF NOT EXISTS primary_concern text,
  ADD COLUMN IF NOT EXISTS regimen_step text,
  ADD COLUMN IF NOT EXISTS inventory_total integer DEFAULT 0,
  ADD COLUMN IF NOT EXISTS clinical_badge text,
  ADD COLUMN IF NOT EXISTS key_ingredients text[],
  ADD COLUMN IF NOT EXISTS texture_profile text,
  ADD COLUMN IF NOT EXISTS hex_swatch text,
  ADD COLUMN IF NOT EXISTS gold_stitch_tier boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS product_highlights text[],
  ADD COLUMN IF NOT EXISTS condition text DEFAULT 'new',
  ADD COLUMN IF NOT EXISTS gtin text,
  ADD COLUMN IF NOT EXISTS mpn text,
  ADD COLUMN IF NOT EXISTS pharmacist_note text,
  ADD COLUMN IF NOT EXISTS is_bestseller boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS asper_category text,
  ADD COLUMN IF NOT EXISTS medical_tags text[],
  ADD COLUMN IF NOT EXISTS biomarker_target text,
  ADD COLUMN IF NOT EXISTS contraindications text;

-- Backfill title from name and handle from id for existing rows
UPDATE public.products SET title = name WHERE title IS NULL;
UPDATE public.products SET handle = id::text WHERE handle IS NULL;
