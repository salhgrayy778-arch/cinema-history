-- Verification batch 28: chapter 18, Postwar Cinema beyond the West.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 512–547. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,532),
 (2,534),
 (3,542),
 (4,546),
 (5,551),
 (6,555),
 (7,562),
 (8,566),
 (9,566),
 (10,567)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=18
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;