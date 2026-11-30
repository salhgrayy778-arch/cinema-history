-- Verification batch 34: chapter 24, Documentary and Experimental Cinema from the Late 1960s to the Present.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- The PDF contains an inserted block of illustration plates before this chapter; physical
-- page indices therefore do not follow a constant offset from printed book pages.
-- Printed range: 731–758. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,775),
 (2,775),
 (3,777),
 (4,780),
 (5,784),
 (6,785),
 (7,790),
 (8,797),
 (9,799),
 (10,799),
 (11,800),
 (12,800)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=24
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;