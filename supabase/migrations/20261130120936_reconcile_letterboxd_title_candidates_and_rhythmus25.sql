begin;

with candidates as (
  select s.id as staging_id,s.source_position,s.title_original,
         s.release_year as list_year,f.id as film_id,f.release_year as film_year,
         count(*) over(partition by s.id) as candidate_count
  from private.letterboxd_list_import_staging s
  join public.films f
    on (
      lower(btrim(f.title_original))=lower(btrim(s.title_original))
      or lower(btrim(regexp_replace(f.title_original,'\s*\([^()]*\)\s*$','')))=lower(btrim(s.title_original))
      or lower(btrim(f.title_original))=lower(btrim(regexp_replace(s.title_original,'\s*\([^()]*\)\s*$','')))
      or lower(btrim(regexp_replace(f.title_original,'\s*\([^()]*\)\s*$','')))=lower(btrim(regexp_replace(s.title_original,'\s*\([^()]*\)\s*$','')))
    )
  where s.source_list_lid='gRHOk'
    and s.match_status='needs_review'
    and f.source_status <> 'pending'
),
safe as (
  select c.*
  from candidates c
  join (
    select film_id,count(distinct list_year) as distinct_list_years
    from candidates
    group by film_id
  ) sh on sh.film_id=c.film_id
  where c.candidate_count=1
    and c.film_year is null
    and c.list_year is not null
    and sh.distinct_list_years=1
),
updated_films as (
  update public.films f
  set release_year=s.list_year,
      research_note=concat_ws(E'\n',nullif(f.research_note,''),
        'Letterboxd metadata enrichment: release year '||s.list_year::text||
        ' from list gRHOk, item '||s.source_position::text||
        '; book page-level verification remains pending.')
  from safe s
  where f.id=s.film_id and f.release_year is null
  returning f.id
)
update private.letterboxd_list_import_staging s
set matched_film_id=safe.film_id,
    match_status='matched',
    import_status='imported',
    source_note='Matched to a unique existing film record with the same title; missing release year filled from Letterboxd. PDF chapter/page verification remains pending.',
    updated_at=now()
from safe
join updated_films uf on uf.id=safe.film_id
where s.id=safe.staging_id;

update private.letterboxd_list_import_staging
set matched_film_id=null,
    match_status='needs_review',
    import_status='staged',
    source_note='Identity warning: the Letterboxd page is directed by Clint Enns and describes a remake of a lost Hans Richter film; do not treat it as the original 1925 work without checking the book PDF.',
    raw_metadata=raw_metadata || jsonb_build_object(
      'letterboxd_tmdb_id',824958,
      'letterboxd_page_director','Clint Enns',
      'identity_warning','Letterboxd page appears to be a remake, not the original Hans Richter film.'
    ),
    updated_at=now()
where source_list_lid='gRHOk' and source_position=455;

update public.films
set source_status='needs_review',
    director='Clint Enns',
    research_note=concat_ws(E'\n',nullif(research_note,''),
      'Identity warning: this Letterboxd page is directed by Clint Enns and describes a remake of a lost Hans Richter film. The book may refer to Hans Richter''s original Rhythmus 25 (1925); confirm against the book PDF before linking.')
where id=3049;

update private.letterboxd_list_import_staging
set source_note='Release year is absent from both the list entry and the accessible Letterboxd film page; kept null pending independent verification.',
    raw_metadata=raw_metadata || jsonb_build_object('letterboxd_tmdb_id',789895,'release_year_status','not provided by Letterboxd page'),
    updated_at=now()
where source_list_lid='gRHOk' and source_position=37;

commit;