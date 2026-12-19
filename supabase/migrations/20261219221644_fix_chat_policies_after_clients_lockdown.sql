-- Regression fix: chat policies referenced clients via EXISTS subqueries,
-- which fail now that SELECT on clients is revoked from anon/authenticated.
-- Repoint all 12 chat policies to a boolean-only SECURITY DEFINER helper.

CREATE OR REPLACE FUNCTION public.is_active_verified_client(p_client_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM clients
    WHERE id = p_client_id AND email_verified = true AND is_active = true
  );
$$;

REVOKE EXECUTE ON FUNCTION public.is_active_verified_client(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_active_verified_client(uuid) TO anon, authenticated;

-- client_chat_sessions
DROP POLICY IF EXISTS "select_own_chat_sessions" ON client_chat_sessions;
CREATE POLICY "select_own_chat_sessions" ON client_chat_sessions
FOR SELECT TO anon, authenticated
USING (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "insert_own_chat_sessions" ON client_chat_sessions;
CREATE POLICY "insert_own_chat_sessions" ON client_chat_sessions
FOR INSERT TO anon, authenticated
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "update_own_chat_sessions" ON client_chat_sessions;
CREATE POLICY "update_own_chat_sessions" ON client_chat_sessions
FOR UPDATE TO anon, authenticated
USING (public.is_active_verified_client(client_id))
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "delete_own_chat_sessions" ON client_chat_sessions;
CREATE POLICY "delete_own_chat_sessions" ON client_chat_sessions
FOR DELETE TO anon, authenticated
USING (public.is_active_verified_client(client_id));

-- client_chat_messages
DROP POLICY IF EXISTS "select_own_chat_messages" ON client_chat_messages;
CREATE POLICY "select_own_chat_messages" ON client_chat_messages
FOR SELECT TO anon, authenticated
USING (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "insert_own_chat_messages" ON client_chat_messages;
CREATE POLICY "insert_own_chat_messages" ON client_chat_messages
FOR INSERT TO anon, authenticated
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "update_own_chat_messages" ON client_chat_messages;
CREATE POLICY "update_own_chat_messages" ON client_chat_messages
FOR UPDATE TO anon, authenticated
USING (public.is_active_verified_client(client_id))
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "delete_own_chat_messages" ON client_chat_messages;
CREATE POLICY "delete_own_chat_messages" ON client_chat_messages
FOR DELETE TO anon, authenticated
USING (public.is_active_verified_client(client_id));

-- client_chat_progress
DROP POLICY IF EXISTS "select_own_chat_progress" ON client_chat_progress;
CREATE POLICY "select_own_chat_progress" ON client_chat_progress
FOR SELECT TO anon, authenticated
USING (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "insert_own_chat_progress" ON client_chat_progress;
CREATE POLICY "insert_own_chat_progress" ON client_chat_progress
FOR INSERT TO anon, authenticated
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "update_own_chat_progress" ON client_chat_progress;
CREATE POLICY "update_own_chat_progress" ON client_chat_progress
FOR UPDATE TO anon, authenticated
USING (public.is_active_verified_client(client_id))
WITH CHECK (public.is_active_verified_client(client_id));

DROP POLICY IF EXISTS "delete_own_chat_progress" ON client_chat_progress;
CREATE POLICY "delete_own_chat_progress" ON client_chat_progress
FOR DELETE TO anon, authenticated
USING (public.is_active_verified_client(client_id));
