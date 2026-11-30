-- Verification batch 36: chapter 26, New Cinemas and New Developments in Europe, the Soviet Union, and the Pacific since the 1970s.
-- TOC entries were cross-checked against the chapter body in the uploaded PDF.
-- Printed range: 788–831. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,832),
 (2,832),
 (3,848),
 (4,853),
 (5,853),
 (6,859),
 (7,864),
 (8,864),
 (9,864),
 (10,866),
 (11,867),
 (12,871),
 (13,871)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=26
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;