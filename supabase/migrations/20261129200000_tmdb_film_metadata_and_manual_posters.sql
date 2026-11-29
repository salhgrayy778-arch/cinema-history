-- TMDB enrichment, user-owned poster overrides, and private secret access.
-- No TMDB credentials are stored in this migration or in GitHub.

alter table public.films
  add column if not exists tmdb_id bigint,
  add column if not exists tmdb_match_status text not null default 'not_checked',
  add column if not exists tmdb_match_confidence numeric(4,3),
  add column if not exists tmdb_candidates jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_checked_at timestamptz,
  add column if not exists tmdb_last_error text,
  add column if not exists tmdb_title text,
  add column if not exists tmdb_original_title text,
  add column if not exists tmdb_release_date date,
  add column if not exists tmdb_poster_path text,
  add column if not exists tmdb_backdrop_path text,
  add column if not exists tmdb_overview text,
  add column if not exists tmdb_tagline text,
  add column if not exists tmdb_runtime_minutes integer,
  add column if not exists tmdb_vote_average numeric(4,2),
  add column if not exists tmdb_vote_count integer,
  add column if not exists tmdb_director text,
  add column if not exists tmdb_genres jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_original_language text,
  add column if not exists tmdb_production_countries jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_cast jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_imdb_id text,
  add column if not exists tmdb_homepage text,
  add column if not exists tmdb_url text;

alter table public.films
  drop constraint if exists films_tmdb_match_status_check;
alter table public.films
  add constraint films_tmdb_match_status_check
  check (tmdb_match_status = any (array['not_checked','matched','needs_review','not_found','manually_linked','error']));

alter table public.films
  drop constraint if exists films_tmdb_match_confidence_check;
alter table public.films
  add constraint films_tmdb_match_confidence_check
  check (tmdb_match_confidence is null or (tmdb_match_confidence >= 0 and tmdb_match_confidence <= 1));

create index if not exists films_tmdb_id_idx on public.films(tmdb_id);
create index if not exists films_tmdb_match_status_idx on public.films(tmdb_match_status);

alter table public.film_user_records
  add column if not exists manual_poster_path text,
  add column if not exists manual_poster_url text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('film-manual-posters','film-manual-posters',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = true,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Users upload own cinema film posters" on storage.objects;
create policy "Users upload own cinema film posters"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'film-manual-posters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "Users update own cinema film posters" on storage.objects;
create policy "Users update own cinema film posters"
on storage.objects for update to authenticated
using (
  bucket_id = 'film-manual-posters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
  bucket_id = 'film-manual-posters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "Users delete own cinema film posters" on storage.objects;
create policy "Users delete own cinema film posters"
on storage.objects for delete to authenticated
using (
  bucket_id = 'film-manual-posters'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create or replace function public.get_tmdb_api_key()
returns text
language sql
security definer
set search_path = ''
as $$
  select decrypted_secret
  from vault.decrypted_secrets
  where name = 'tmdb_api_key'
  order by updated_at desc
  limit 1;
$$;

revoke all on function public.get_tmdb_api_key() from public;
revoke all on function public.get_tmdb_api_key() from anon;
revoke all on function public.get_tmdb_api_key() from authenticated;
grant execute on function public.get_tmdb_api_key() to service_role;
