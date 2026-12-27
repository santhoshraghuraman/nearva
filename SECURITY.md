# Security Policy

## Reporting a vulnerability

Do not publish credentials, customer data, access tokens, or exploit details in a public issue. Contact the repository owner privately through GitHub's private vulnerability reporting feature when available.

## Deployment requirements

- The FastAPI deployment requires SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, and a SESSION_SECRET_KEY containing at least 32 random characters.
- Set a unique ADMIN_PASSWORD of at least 16 characters.
- Set APP_ENV=production, OTP_DEV_MODE=false, and DEMO_SUBSCRIPTIONS_ENABLED=false.
- Set SOCKETIO_ALLOWED_ORIGINS to the exact production origins.
- Keep the Supabase service-role key, MSG91 credentials, Cloudinary API secret, admin password, and session key in server-side deployment secrets only. Never expose them with a NEXT_PUBLIC_ prefix or in browser code.
- Apply security_lockdown.sql in the Supabase SQL Editor after confirming the FastAPI service-role key is configured. The migration disables direct anon and authenticated access to public-schema tables and removes permissive policies. The application accesses data through its authenticated server API.
- Rotate credentials that have ever appeared in repository files or Git history. Removing a file from the current branch does not erase its earlier Git objects.

## Local development

Use a separate Supabase project with synthetic data. Enable development OTP or demo subscription behavior only with APP_ENV=development. Never enable these flags on Vercel production.
