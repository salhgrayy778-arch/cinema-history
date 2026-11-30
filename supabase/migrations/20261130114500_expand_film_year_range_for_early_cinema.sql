-- Expand accepted release years to include early pre-cinema motion-picture records.
-- Letterboxd's Film History list includes entries from 1878, so the former 1880
-- lower bound rejected valid early-cinema years during staging and catalog import.
alter table public.films
  drop constraint if exists films_release_year_check;
alter table public.films
  add constraint films_release_year_check
  check (release_year is null or (release_year >= 1870 and release_year <= 2100));

alter table private.letterboxd_list_import_staging
  drop constraint if exists letterboxd_list_import_staging_release_year_check;
alter table private.letterboxd_list_import_staging
  add constraint letterboxd_list_import_staging_release_year_check
  check (release_year is null or (release_year >= 1870 and release_year <= 2100));