-- Add explicit TMDB media type and TV-series metadata.
-- Unverified records keep their media type NULL until a movie or TV result is confirmed.

alter table public.films
  add column if not exists tmdb_media_type text,
  add column if not exists tmdb_first_air_date date,
  add column if not exists tmdb_last_air_date date,
  add column if not exists tmdb_season_count integer,
  add column if not exists tmdb_episode_count integer,
  add column if not exists tmdb_episode_runtime_minutes integer,
  add column if not exists tmdb_created_by text,
  add column if not exists tmdb_networks jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_tv_status text;

alter table public.films
  alter column tmdb_media_type drop default,
  alter column tmdb_media_type drop not null;

update public.films
set tmdb_media_type = null
where tmdb_match_status not in ('matched', 'manually_linked');

alter table public.films
  drop constraint if exists films_tmdb_media_type_check;

alter table public.films
  add constraint films_tmdb_media_type_check
  check (tmdb_media_type is null or tmdb_media_type = any (array['movie', 'tv']));

comment on column public.films.tmdb_media_type is
  'TMDB namespace used for the linked record: movie or tv. NULL means not yet confirmed.';
comment on column public.films.tmdb_episode_runtime_minutes is
  'Typical episode runtime in minutes for a linked TV series.';
comment on column public.films.tmdb_created_by is
  'Creator names from TMDB for a linked TV series.';
