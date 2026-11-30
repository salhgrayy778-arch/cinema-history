-- Verification batch 31: chapter 21, Postwar Documentary and Experimental Cinema, 1945–mid-1960s.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 620–662. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,640),
 (2,646),
 (3,647),
 (4,650),
 (5,651),
 (6,654),
 (7,656),
 (8,669),
 (9,677),
 (10,677)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=21
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;