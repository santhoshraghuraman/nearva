-- Nearva workers table schema.
-- The application accesses this table through the FastAPI server using a
-- server-only SUPABASE_SERVICE_ROLE_KEY. Do not add public anon/authenticated
-- policies here. Apply security_lockdown.sql after all schema migrations.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS public.workers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    service TEXT NOT NULL,
    experience INTEGER,
    area TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    availability TEXT DEFAULT 'Offline',
    is_online BOOLEAN DEFAULT false,
    status TEXT DEFAULT 'offline' CHECK (status IN ('online', 'offline')),
    last_status_update TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
    last_active TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
    account_status TEXT DEFAULT 'Pending' CHECK (account_status IN ('Pending', 'Approved', 'Rejected')),
    profile_photo TEXT,
    rating_avg DOUBLE PRECISION DEFAULT 4.5,
    review_count INTEGER DEFAULT 0,
    is_verified BOOLEAN DEFAULT false,
    completed_jobs INTEGER DEFAULT 0
);

ALTER TABLE public.workers ENABLE ROW LEVEL SECURITY;
