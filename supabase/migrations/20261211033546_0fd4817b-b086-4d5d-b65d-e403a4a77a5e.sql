CREATE OR REPLACE VIEW public.client_directory AS
SELECT id, name, terminal_location, app_url
FROM public.clients;

ALTER VIEW public.client_directory SET (security_invoker = true);

GRANT SELECT (app_url) ON TABLE public.clients TO anon, authenticated;
GRANT SELECT ON public.client_directory TO anon, authenticated, service_role;