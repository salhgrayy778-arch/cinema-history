-- Verification batch 26: chapter 16, Postwar European Cinema: Neorealism and Other Trends.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 458–486. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,478),
 (2,479),
 (3,480),
 (4,481),
 (5,487),
 (6,487),
 (7,488),
 (8,491),
 (9,495),
 (10,499),
 (11,502),
 (12,504),
 (13,504)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=16
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;