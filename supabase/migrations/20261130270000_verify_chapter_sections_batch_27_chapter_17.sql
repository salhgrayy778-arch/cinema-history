-- Verification batch 27: chapter 17, Postwar European Cinema: France, Scandinavia, and Britain.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 487–511. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,507),
 (2,507),
 (3,510),
 (4,512),
 (5,517),
 (6,521),
 (7,522),
 (8,527),
 (9,528),
 (10,531)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=17
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;