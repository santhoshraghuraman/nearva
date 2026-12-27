-- User table for OTP-based authentication.
-- All reads/writes must go through the authenticated FastAPI server.
-- Do not create policies granting direct anon/authenticated access.
-- Apply security_lockdown.sql after all schema migrations.

CREATE TABLE IF NOT EXISTS public.users (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    phone TEXT NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    last_login TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_users_phone ON public.users(phone);
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
