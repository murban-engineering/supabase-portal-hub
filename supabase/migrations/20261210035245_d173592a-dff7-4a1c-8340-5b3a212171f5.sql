DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.clients WHERE id = '2560e046-46b6-43f2-8cd2-ebc76473e0fe'::uuid
  ) OR NOT EXISTS (
    SELECT 1 FROM public.clients WHERE id = '55ff7925-6de9-49de-8c05-e5ce881f29b3'::uuid
  ) THEN
    RAISE EXCEPTION 'Expected Salim Wazaran client records were not found';
  END IF;
END $$;

UPDATE public.clients AS shared_app
SET password = original_app.password,
    updated_at = now()
FROM public.clients AS original_app
WHERE original_app.id = '2560e046-46b6-43f2-8cd2-ebc76473e0fe'::uuid
  AND shared_app.id = '55ff7925-6de9-49de-8c05-e5ce881f29b3'::uuid;

DROP POLICY IF EXISTS "Anyone can view clients" ON public.clients;
DROP POLICY IF EXISTS "Anyone can update client password" ON public.clients;
REVOKE ALL ON TABLE public.clients FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.clients TO service_role;

CREATE OR REPLACE VIEW public.client_directory WITH (security_invoker = false) AS
SELECT id, name, app_url, terminal_location
FROM public.clients;

GRANT SELECT ON public.client_directory TO anon, authenticated, service_role;