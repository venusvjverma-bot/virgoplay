CREATE OR REPLACE FUNCTION public.get_client_profile(p_client_id uuid, p_session_token text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_client clients%ROWTYPE;
BEGIN
  IF p_session_token IS NULL OR NOT verify_client_session(p_client_id, p_session_token) THEN
    RETURN jsonb_build_object('success', false, 'error', 'Unauthorized: invalid or expired session');
  END IF;

  SELECT * INTO v_client FROM clients WHERE id = p_client_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'Client not found');
  END IF;

  RETURN jsonb_build_object('success', true, 'client', jsonb_build_object(
    'id', v_client.id,
    'email', v_client.email,
    'email_verified', v_client.email_verified,
    'is_active', v_client.is_active,
    'created_at', v_client.created_at,
    'full_name', v_client.full_name,
    'phone', v_client.phone,
    'country', v_client.country,
    'credit_balance', v_client.credit_balance
  ));
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_client_profile(uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_client_profile(uuid, text) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.admin_list_clients()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_super_admin() THEN
    RETURN jsonb_build_object('success', false, 'error', 'Unauthorized: super admin required');
  END IF;

  RETURN jsonb_build_object('success', true, 'clients', COALESCE((
    SELECT jsonb_agg(jsonb_build_object(
      'id', c.id,
      'email', c.email,
      'email_verified', c.email_verified,
      'is_active', c.is_active,
      'credit_balance', c.credit_balance,
      'created_at', c.created_at,
      'full_name', c.full_name,
      'phone', c.phone,
      'country', c.country
    ) ORDER BY c.created_at DESC)
    FROM clients c
  ), '[]'::jsonb));
END;
$$;

REVOKE EXECUTE ON FUNCTION public.admin_list_clients() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_list_clients() TO authenticated;
