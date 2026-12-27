from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "main.py").read_text(encoding="utf-8")


class NearvaSecurityStaticTests(unittest.TestCase):
    def test_server_only_supabase_role_is_required(self):
        self.assertIn('SUPABASE_SERVICE_ROLE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")', MAIN)
        self.assertIn('if not SUPABASE_URL or not SUPABASE_SERVICE_ROLE_KEY:', MAIN)
        self.assertNotRegex(MAIN, r'os\.environ\.get\(["\']SUPABASE_KEY["\']')
        self.assertNotIn('SUPABASE_KEY = os.environ.get', MAIN)

    def test_session_secret_is_required_without_fallback(self):
        self.assertIn('SESSION_SECRET_KEY = os.environ.get("SESSION_SECRET_KEY")', MAIN)
        self.assertIn('len(SESSION_SECRET_KEY) < 32', MAIN)
        self.assertNotRegex(MAIN, r'SESSION_SECRET_KEY.{0,80}fallback-secret')

    def test_hardcoded_otp_bypass_is_absent(self):
        self.assertNotIn('HARDCODED TEST ACCOUNTS', MAIN)
        self.assertNotIn('TEST_ACCOUNTS = {', MAIN)
        self.assertRegex(MAIN, r'OTP_DEV_MODE.*APP_ENV.*development')

    def test_demo_subscription_is_not_enabled_by_default(self):
        self.assertIn('DEMO_SUBSCRIPTIONS_ENABLED', MAIN)
        self.assertIn('APP_ENV', MAIN)
        self.assertIn('Subscription activation must be completed through the payment provider', MAIN)

    def test_chat_message_routes_enforce_participant_ownership(self):
        self.assertIn('_chat_room_allowed(request.session, str(chat_id))', MAIN)
        self.assertIn('_chat_room_allowed(request.session, chat_id)', MAIN)
        self.assertIn('You can only delete your own messages.', MAIN)

    def test_job_routes_enforce_owner_and_worker_assignment(self):
        self.assertIn('Sign in before requesting a service.', MAIN)
        self.assertIn('You can only view your own job requests.', MAIN)
        self.assertIn('You are not assigned to this job.', MAIN)
        self.assertIn('Invalid job status transition.', MAIN)

    def test_admin_routes_use_server_session_guard(self):
        for route in ('approve_worker', 'reject_worker', 'delete_worker', 'toggle_availability', 'admin_create_ambassador', 'admin_toggle_ambassador', 'admin_delete_ambassador', 'admin_delete_user'):
            start = MAIN.find(f'def {route}(')
            self.assertGreaterEqual(start, 0, route)
            body = MAIN[start:start + 700]
            self.assertTrue('_is_admin_session(request.session)' in body or 'request.session.get("admin_logged_in")' in body, route)

    def test_all_legacy_sql_files_are_not_opening_rls(self):
        for path in ROOT.glob('*.sql'):
            if path.name == 'security_lockdown.sql':
                continue
            sql = path.read_text(encoding='utf-8')
            self.assertNotRegex(sql, r'CREATE\s+POLICY')
            self.assertNotRegex(sql, r'USING\s*\(\s*true\s*\)|WITH\s+CHECK\s*\(\s*true\s*\)')

    def test_private_database_and_deployment_artifacts_are_not_tracked(self):
        forbidden = ('app.py', 'instance/nearva.db', 'vercel_env.txt', 'vercel_out.txt', 'vercel_out_utf8.txt', 'ambassador_password_fix.sql', 'fix_ambassador_passwords.sql')
        for path in forbidden:
            self.assertFalse((ROOT / path).exists(), path)


if __name__ == '__main__':
    unittest.main()
