REVOKE EXECUTE ON FUNCTION public.create_client_session(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.create_client_session(uuid) TO service_role;
