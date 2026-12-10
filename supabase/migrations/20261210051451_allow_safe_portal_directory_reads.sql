ALTER VIEW public.client_directory SET (security_invoker = true);

DROP POLICY IF EXISTS "Deny direct client reads" ON public.clients;
DROP POLICY IF EXISTS "Public portal directory reads" ON public.clients;
CREATE POLICY "Public portal directory reads"
  ON public.clients
  FOR SELECT
  TO anon, authenticated
  USING (true);

GRANT SELECT (id, name, terminal_location)
  ON TABLE public.clients
  TO anon, authenticated;

GRANT SELECT ON public.client_directory TO anon, authenticated;
