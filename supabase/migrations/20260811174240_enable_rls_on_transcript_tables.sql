-- Close the hole the Supabase security advisor flagged as rls_disabled_in_public.
--
-- Both transcript tables sat in the public schema with RLS off and full DML
-- granted to `anon`, so anyone holding the project URL and the (publishable)
-- anon key could read, edit, or delete every stored conversation over PostgREST.
--
-- Nothing in this app talks to PostgREST. The site connects with Drizzle as the
-- `postgres` role, which has BYPASSRLS, so enabling RLS costs the app nothing.
-- Deliberately no policies: no policy means no rows for anon or authenticated.
-- Deliberately not FORCE ROW LEVEL SECURITY either — that would also apply to
-- the table owner and break transcript logging.

alter table public.conversations enable row level security;
alter table public.messages enable row level security;

-- Belt and braces: RLS alone would suffice, but the API roles have no business
-- holding privileges on these tables at all. A future policy added by mistake
-- then cannot expose anything.
revoke all on table public.conversations from anon, authenticated;
revoke all on table public.messages from anon, authenticated;
