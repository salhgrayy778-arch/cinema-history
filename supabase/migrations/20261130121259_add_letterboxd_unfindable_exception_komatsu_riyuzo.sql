begin;

insert into public.films(title_original,release_year,source_status,research_note)
select 'Komatsu Riyuzo',1930,'needs_review',
       'Candidate exception from the Letterboxd list: marked "unable to find" and associated with book page 167. Title identity and whether this is a film title, person, or transcription variant must be checked against the PDF before verification.'
where not exists (
  select 1 from public.films
  where lower(btrim(title_original))='komatsu riyuzo'
    and release_year=1930
);

insert into private.letterboxd_list_import_staging(
  source_list_lid,source_list_url,source_list_title,source_list_owner,
  source_list_updated_at,source_list_count,source_position,source_page,
  title_original,release_year,letterboxd_slug,letterboxd_url,
  match_status,import_status,source_note,raw_metadata
)
values (
  'gRHOk',
  'https://letterboxd.com/moviedoc/list/films-included-in-film-history-an-introduction/',
  'Films included in Film History: An Introduction, 4th Edition (Thompson and Bordwell)',
  'moviedoc','2026-02-19T07:05:39.648Z',4252,4253,43,
  'Komatsu Riyuzo',1930,null,null,
  'needs_review','staged',
  'Exception note on Letterboxd: unable to find; associated with book page 167. This is not one of the 4,252 standard list entries and requires PDF verification.',
  '{"list_exception":true,"book_page":167,"note":"Unable to find on Letterboxd"}'::jsonb
)
on conflict(source_list_lid,source_position) do nothing;

commit;