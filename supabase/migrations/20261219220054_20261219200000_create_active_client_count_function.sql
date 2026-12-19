CREATE OR REPLACE FUNCTION public.get_active_client_count()
RETURNS integer
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT count(*)::integer FROM clients WHERE is_active = true;
$$;

REVOKE EXECUTE ON FUNCTION public.get_active_client_count() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_active_client_count() TO anon, authenticated;
