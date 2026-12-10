CREATE OR REPLACE VIEW public.client_directory
WITH (security_invoker = false)
AS
SELECT id, name, terminal_location
FROM public.clients;

GRANT SELECT ON public.client_directory TO anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.authenticate_client(
  p_client_id uuid,
  p_password text,
  p_terminal_location text
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET row_security = off
AS $$
DECLARE
  app_url text;
BEGIN
  SELECT c.app_url
    INTO app_url
  FROM public.clients AS c
  WHERE c.id = p_client_id
    AND c.password = p_password
    AND (
      c.terminal_location IS NULL
      OR lower(btrim(c.terminal_location)) = lower(btrim(coalesce(p_terminal_location, '')))
    )
  LIMIT 1;

  RETURN app_url;
END;
$$;

REVOKE ALL ON FUNCTION public.authenticate_client(uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.authenticate_client(uuid, text, text) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.reset_client_password(
  p_client_id uuid,
  p_current_password text,
  p_new_password text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET row_security = off
AS $$
DECLARE
  updated_count integer;
BEGIN
  UPDATE public.clients AS c
  SET password = p_new_password,
      updated_at = pg_catalog.now()
  WHERE c.id = p_client_id
    AND c.password = p_current_password
    AND length(p_new_password) >= 3;

  GET DIAGNOSTICS updated_count = ROW_COUNT;
  RETURN updated_count = 1;
END;
$$;

REVOKE ALL ON FUNCTION public.reset_client_password(uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.reset_client_password(uuid, text, text) TO anon, authenticated;
