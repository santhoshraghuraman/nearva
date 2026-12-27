-- Feedbacks table for ratings and comments.
-- Do not create anonymous or authenticated table policies here.
-- The server accesses this table through the FastAPI service-role API.
-- Apply security_lockdown.sql after all schema migrations.

CREATE TABLE IF NOT EXISTS public.feedbacks (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    job_id UUID REFERENCES public.job_requests(id) NOT NULL,
    user_id UUID REFERENCES public.users(id) NOT NULL,
    worker_id UUID REFERENCES public.workers(id) NOT NULL,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5) NOT NULL,
    comment TEXT,
    UNIQUE(job_id)
);

ALTER TABLE public.feedbacks ENABLE ROW LEVEL SECURITY;
