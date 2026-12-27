-- Nearva Ambassador System Migration.
-- All ambassador data must be accessed through the authenticated FastAPI API.
-- Do not create public anon/authenticated policies.
-- Apply security_lockdown.sql after all schema migrations.

CREATE TABLE IF NOT EXISTS public.ambassadors (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    area TEXT NOT NULL,
    password_hash TEXT,
    status TEXT DEFAULT 'active',
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE public.ambassadors ADD COLUMN IF NOT EXISTS password_hash TEXT;
ALTER TABLE public.ambassadors ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active';
ALTER TABLE public.ambassadors ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT now();
ALTER TABLE public.ambassadors ENABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS idx_ambassadors_phone ON public.ambassadors(phone);
