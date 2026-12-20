-- Step 1 of client chat data hardening: add session-verified RPC paths for
-- all logged-in-client reads/writes on the 5 client data tables.
-- Existing direct table policies stay untouched until step 2 (after live tests).
-- Every RPC verifies the caller with verify_client_session and only touches
-- rows belonging to p_client_id.

-- ── Reads ────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.client_get_spending_history(
  p_client_id uuid, p_session_token text, p_limit integer DEFAULT 20
)
RETURNS SETOF client_spending_history
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  RETURN QUERY
    SELECT * FROM client_spending_history
    WHERE client_id = p_client_id
    ORDER BY created_at DESC
    LIMIT LEAST(GREATEST(COALESCE(p_limit, 20), 1), 100);
END;
$$;

CREATE OR REPLACE FUNCTION public.client_get_chat_sessions(
  p_client_id uuid, p_session_token text
)
RETURNS SETOF client_chat_sessions
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  RETURN QUERY
    SELECT * FROM client_chat_sessions
    WHERE client_id = p_client_id
    ORDER BY last_active_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.client_get_chat_progress(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  v_result jsonb;
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  SELECT to_jsonb(p) INTO v_result
  FROM client_chat_progress p
  WHERE p.client_id = p_client_id AND p.role_id = p_role_id AND p.creator_id = p_creator_id;
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION public.client_get_chat_messages(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  v_result jsonb;
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  SELECT to_jsonb(m) INTO v_result
  FROM client_chat_messages m
  WHERE m.client_id = p_client_id AND m.role_id = p_role_id AND m.creator_id = p_creator_id;
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION public.client_get_media_unlocks(
  p_client_id uuid, p_session_token text, p_media_urls text[]
)
RETURNS SETOF client_media_unlocks
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  RETURN QUERY
    SELECT * FROM client_media_unlocks
    WHERE client_id = p_client_id
      AND media_url = ANY(COALESCE(p_media_urls, ARRAY[]::text[]));
END;
$$;

-- ── Writes ───────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.client_save_chat_session(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  INSERT INTO client_chat_sessions (client_id, role_id, creator_id, last_active_at)
  VALUES (p_client_id, p_role_id, p_creator_id, now())
  ON CONFLICT (client_id, role_id, creator_id)
  DO UPDATE SET last_active_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.client_save_chat_messages(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid,
  p_messages jsonb, p_chat_ended boolean
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  INSERT INTO client_chat_messages (client_id, role_id, creator_id, messages, chat_ended, updated_at)
  VALUES (p_client_id, p_role_id, p_creator_id, COALESCE(p_messages, '[]'::jsonb), COALESCE(p_chat_ended, false), now())
  ON CONFLICT (client_id, role_id, creator_id)
  DO UPDATE SET messages = EXCLUDED.messages, chat_ended = EXCLUDED.chat_ended, updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.client_save_chat_progress(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid,
  p_scene_index integer, p_scene_reply_count integer
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  INSERT INTO client_chat_progress (client_id, role_id, creator_id, scene_index, scene_reply_count, updated_at)
  VALUES (p_client_id, p_role_id, p_creator_id, GREATEST(COALESCE(p_scene_index, 0), 0), GREATEST(COALESCE(p_scene_reply_count, 0), 0), now())
  ON CONFLICT (client_id, role_id, creator_id)
  DO UPDATE SET scene_index = EXCLUDED.scene_index, scene_reply_count = EXCLUDED.scene_reply_count, updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.client_clear_chat_messages(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  DELETE FROM client_chat_messages
  WHERE client_id = p_client_id AND role_id = p_role_id AND creator_id = p_creator_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.client_clear_chat_progress(
  p_client_id uuid, p_session_token text, p_role_id uuid, p_creator_id uuid
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.verify_client_session(p_client_id, p_session_token) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  DELETE FROM client_chat_progress
  WHERE client_id = p_client_id AND role_id = p_role_id AND creator_id = p_creator_id;
END;
$$;

-- ── EXECUTE grants: frontend calls these with the anon key + session token ──

REVOKE EXECUTE ON FUNCTION public.client_get_spending_history(uuid, text, integer) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_get_chat_sessions(uuid, text) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_get_chat_progress(uuid, text, uuid, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_get_chat_messages(uuid, text, uuid, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_get_media_unlocks(uuid, text, text[]) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_save_chat_session(uuid, text, uuid, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_save_chat_messages(uuid, text, uuid, uuid, jsonb, boolean) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_save_chat_progress(uuid, text, uuid, uuid, integer, integer) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_clear_chat_messages(uuid, text, uuid, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.client_clear_chat_progress(uuid, text, uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.client_get_spending_history(uuid, text, integer) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_get_chat_sessions(uuid, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_get_chat_progress(uuid, text, uuid, uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_get_chat_messages(uuid, text, uuid, uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_get_media_unlocks(uuid, text, text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_save_chat_session(uuid, text, uuid, uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_save_chat_messages(uuid, text, uuid, uuid, jsonb, boolean) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_save_chat_progress(uuid, text, uuid, uuid, integer, integer) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_clear_chat_messages(uuid, text, uuid, uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.client_clear_chat_progress(uuid, text, uuid, uuid) TO anon, authenticated;
