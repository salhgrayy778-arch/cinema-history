-- Verification batch 24: chapter 14, Leftists, Documentary, and Experimental Cinema, 1929–1945.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 392–421. source_pdf_page is the physical 1-based PDF page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,412),
 (2,413),
 (3,414),
 (4,415),
 (5,416),
 (6,417),
 (7,418),
 (8,418),
 (9,419),
 (10,420),
 (11,423),
 (12,424),
 (13,426),
 (14,429),
 (15,430)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=14
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;