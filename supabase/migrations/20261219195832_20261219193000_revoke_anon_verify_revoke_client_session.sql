REVOKE EXECUTE ON FUNCTION public.verify_client_session(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.verify_client_session(uuid, text) TO service_role;
REVOKE EXECUTE ON FUNCTION public.revoke_client_sessions(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.revoke_client_sessions(uuid) TO service_role;
