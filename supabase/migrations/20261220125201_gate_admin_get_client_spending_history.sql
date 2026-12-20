-- Add the missing super-admin gate to admin_get_client_spending_history.
CREATE OR REPLACE FUNCTION public.admin_get_client_spending_history(p_client_id uuid)
RETURNS SETOF client_spending_history
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.is_super_admin() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
  RETURN QUERY
    SELECT * FROM client_spending_history
    WHERE client_id = p_client_id
    ORDER BY created_at DESC;
END;
$$;
