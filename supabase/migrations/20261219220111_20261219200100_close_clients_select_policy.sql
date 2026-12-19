DROP POLICY IF EXISTS "anon_select_clients" ON clients;

REVOKE SELECT ON clients FROM anon, authenticated;
GRANT SELECT ON clients TO service_role;
