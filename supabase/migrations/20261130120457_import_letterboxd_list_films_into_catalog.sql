begin;

with e as (
  select id,release_year,
         lower(btrim(title_original)) as t,
         lower(btrim(regexp_replace(title_original,'\s*\([^()]*\)\s*$',''))) as base_t
  from public.films
  where source_status <> 'pending'
),
l as (
  select id,release_year,title_original,
         lower(btrim(title_original)) as t,
         lower(btrim(regexp_replace(title_original,'\s*\([^()]*\)\s*$',''))) as base_t
  from private.letterboxd_list_import_staging
  where source_list_lid='gRHOk' and match_status in ('pending','not_found')
),
c as (
  select l.id,
         count(e.id) as any_title_candidates,
         count(e.id) filter(where e.release_year is not distinct from l.release_year) as same_year_candidates,
         min(e.id) filter(where e.release_year is not distinct from l.release_year) as candidate_film_id
  from l
  left join e on (e.t=l.t or e.base_t=l.t or e.t=l.base_t or e.base_t=l.base_t)
  group by l.id
)
update private.letterboxd_list_import_staging s
set matched_film_id=case when c.same_year_candidates=1 then c.candidate_film_id else null end,
    match_status=case
      when c.same_year_candidates=1 then 'matched'
      when c.any_title_candidates>0 then 'needs_review'
      else 'not_found'
    end,
    import_status=case when c.same_year_candidates=1 then 'imported' else 'staged' end,
    source_note=case
      when c.same_year_candidates=1 then 'Matched to original public.films catalog by normalized title and release year; Letterboxd source retained. Book chapter/page verification remains pending.'
      when c.any_title_candidates>0 then 'A same or base title exists in the original public.films catalog but the release year does not match or is missing; manual review required before linking.'
      else 'No title candidate exists in the original public.films catalog; queued for canonical catalog insertion from Letterboxd metadata.'
    end,
    updated_at=now()
from c
where s.id=c.id;

with new_rows as (
  select distinct on (lower(btrim(s.title_original)),s.release_year)
         s.title_original,s.release_year,
         min(s.source_position) over(partition by lower(btrim(s.title_original)),s.release_year) as first_position,
         min(s.source_page) over(partition by lower(btrim(s.title_original)),s.release_year) as first_page
  from private.letterboxd_list_import_staging s
  where s.source_list_lid='gRHOk' and s.match_status='not_found'
  order by lower(btrim(s.title_original)),s.release_year,s.source_position
)
insert into public.films(title_original,release_year,source_status,research_note)
select n.title_original,n.release_year,'pending',
       'Source: Letterboxd list "Films included in Film History: An Introduction, 4th Edition (Thompson and Bordwell)" by moviedoc. First list position '||
       n.first_position::text||', page '||n.first_page::text||
       '. Title/year transcribed from Letterboxd; not yet cross-checked against the book PDF; no chapter/page mention assigned.'
from new_rows n
where not exists (
  select 1 from public.films f
  where lower(btrim(f.title_original))=lower(btrim(n.title_original))
    and f.release_year is not distinct from n.release_year
);

with matches as (
  select s.id as staging_id,min(f.id) as film_id,count(f.id) as n
  from private.letterboxd_list_import_staging s
  join public.films f
    on lower(btrim(f.title_original))=lower(btrim(s.title_original))
   and f.release_year is not distinct from s.release_year
   and f.source_status='pending'
  where s.source_list_lid='gRHOk' and s.match_status='not_found'
  group by s.id
)
update private.letterboxd_list_import_staging s
set matched_film_id=m.film_id,
    match_status='matched',
    import_status='imported',
    source_note='Linked to canonical public.films record created from the Letterboxd source list; PDF chapter/page verification remains pending.',
    updated_at=now()
from matches m
where s.id=m.staging_id and m.n=1;

commit;