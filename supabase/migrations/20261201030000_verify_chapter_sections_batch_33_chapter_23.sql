-- Verification batch 33: chapter 23, Political-Critical Cinema of the 1960s–1970s.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 696–730. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,716),
 (2,716),
 (3,720),
 (4,722),
 (5,726),
 (6,730),
 (7,731),
 (8,739),
 (9,741),
 (10,741),
 (11,743),
 (12,746)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=23
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;