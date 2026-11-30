-- Add explicit TMDB media type and TV-series metadata.
-- Existing catalogue rows remain movies by default; no film or user data is deleted.

alter table public.films
  add column if not exists tmdb_media_type text not null default 'movie',
  add column if not exists tmdb_first_air_date date,
  add column if not exists tmdb_last_air_date date,
  add column if not exists tmdb_season_count integer,
  add column if not exists tmdb_episode_count integer,
  add column if not exists tmdb_episode_runtime_minutes integer,
  add column if not exists tmdb_created_by text,
  add column if not exists tmdb_networks jsonb not null default '[]'::jsonb,
  add column if not exists tmdb_tv_status text;

alter table public.films
  drop constraint if exists films_tmdb_media_type_check;

alter table public.films
  add constraint films_tmdb_media_type_check
  check (tmdb_media_type = any (array['movie', 'tv']));

comment on column public.films.tmdb_media_type is
  'TMDB namespace used for the linked record: movie or tv. Existing rows default to movie.';
comment on column public.films.tmdb_episode_runtime_minutes is
  'Typical episode runtime in minutes for a linked TV series.';
comment on column public.films.tmdb_created_by is
  'Creator names from TMDB for a linked TV series.';
