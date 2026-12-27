-- Worker verification system.
-- Identity-document URLs are private and must never be exposed through
-- public anon/authenticated table access. Application access is server-side.
-- Apply security_lockdown.sql after all schema migrations.

ALTER TABLE public.workers
ADD COLUMN IF NOT EXISTS verification_status TEXT DEFAULT 'PENDING'
CHECK (verification_status IN ('PENDING', 'UNDER_REVIEW', 'VERIFIED', 'REJECTED'));

UPDATE public.workers SET verification_status = 'VERIFIED' WHERE account_status = 'Approved';
UPDATE public.workers SET verification_status = 'PENDING' WHERE verification_status IS NULL;

CREATE TABLE IF NOT EXISTS public.verifications (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    worker_id UUID REFERENCES public.workers(id) ON DELETE CASCADE,
    id_front_url TEXT NOT NULL,
    id_back_url TEXT NOT NULL,
    selfie_url TEXT NOT NULL,
    status TEXT DEFAULT 'UNDER_REVIEW' CHECK (status IN ('UNDER_REVIEW', 'VERIFIED', 'REJECTED')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.verifications ENABLE ROW LEVEL SECURITY;
