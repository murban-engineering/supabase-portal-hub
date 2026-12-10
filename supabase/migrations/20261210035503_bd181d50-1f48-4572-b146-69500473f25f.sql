DROP VIEW IF EXISTS public.client_directory;

CREATE POLICY "Deny direct client reads"
ON public.clients
FOR SELECT
TO anon, authenticated
USING (false);