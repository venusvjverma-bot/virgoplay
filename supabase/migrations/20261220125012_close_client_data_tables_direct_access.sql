-- Step 2 of client chat data hardening: close direct browser access to the
-- 5 client data tables. All logged-in-client access now flows through the
-- session-verified RPCs (20261220110950); admin access through
-- admin_get_client_spending_history; edge functions keep service-role access.

-- ── 1. Admin spending-history reader ─────────────────────────────────────

CREATE OR REPLACE FUNCTION public.admin_get_client_spending_history(p_client_id uuid)
RETURNS SETOF client_spending_history
LANGUAGE sql SECURITY DEFINER SET search_path = public
AS $$
  SELECT * FROM client_spending_history
  WHERE client_id = p_client_id
  ORDER BY created_at DESC;
$$;

REVOKE EXECUTE ON FUNCTION public.admin_get_client_spending_history(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_get_client_spending_history(uuid) TO authenticated;

-- ── 2. Close direct access on all 5 tables ───────────────────────────────

-- client_chat_sessions
DROP POLICY IF EXISTS "select_own_chat_sessions" ON client_chat_sessions;
DROP POLICY IF EXISTS "insert_own_chat_sessions" ON client_chat_sessions;
DROP POLICY IF EXISTS "update_own_chat_sessions" ON client_chat_sessions;
DROP POLICY IF EXISTS "delete_own_chat_sessions" ON client_chat_sessions;

-- client_chat_messages
DROP POLICY IF EXISTS "select_own_chat_messages" ON client_chat_messages;
DROP POLICY IF EXISTS "insert_own_chat_messages" ON client_chat_messages;
DROP POLICY IF EXISTS "update_own_chat_messages" ON client_chat_messages;
DROP POLICY IF EXISTS "delete_own_chat_messages" ON client_chat_messages;

-- client_chat_progress
DROP POLICY IF EXISTS "select_own_chat_progress" ON client_chat_progress;
DROP POLICY IF EXISTS "insert_own_chat_progress" ON client_chat_progress;
DROP POLICY IF EXISTS "update_own_chat_progress" ON client_chat_progress;
DROP POLICY IF EXISTS "delete_own_chat_progress" ON client_chat_progress;

-- client_media_unlocks
DROP POLICY IF EXISTS "select_unlocks" ON client_media_unlocks;

-- client_spending_history
DROP POLICY IF EXISTS "anon_select_spending_history" ON client_spending_history;

REVOKE SELECT, INSERT, UPDATE, DELETE ON client_chat_sessions FROM anon, authenticated;
REVOKE SELECT, INSERT, UPDATE, DELETE ON client_chat_messages FROM anon, authenticated;
REVOKE SELECT, INSERT, UPDATE, DELETE ON client_chat_progress FROM anon, authenticated;
REVOKE SELECT, INSERT, UPDATE, DELETE ON client_spending_history FROM anon, authenticated;
REVOKE SELECT, INSERT, UPDATE, DELETE ON client_media_unlocks FROM anon, authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON client_chat_sessions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON client_chat_messages TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON client_chat_progress TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON client_spending_history TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON client_media_unlocks TO service_role;
