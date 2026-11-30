-- Verification batch 21: chapter 8, International Trends of the 1920s.
-- Headings were cross-checked against the chapter body in the uploaded Persian PDF,
-- printed pages 220–253. source_pdf_page stores the physical PDF page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,236),
 (2,239),
 (3,240),
 (4,243),
 (5,244),
 (6,248),
 (7,249),
 (8,253),
 (9,261),
 (10,261),
 (11,264)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=8
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;