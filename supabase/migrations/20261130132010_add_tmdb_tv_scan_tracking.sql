-- Track TV-only rescans of ambiguous catalogue records to keep batches moving.
alter table public.films
  add column if not exists tmdb_tv_scanned_at timestamptz;

comment on column public.films.tmdb_tv_scanned_at is
  'Timestamp of a completed TV-only TMDB scan for an ambiguous, not-yet-typed record.';
