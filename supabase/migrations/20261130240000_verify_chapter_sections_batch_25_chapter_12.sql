-- Verification batch 25: chapter 12, Cinema and the State:
-- the Soviet Union, Germany, and Italy, 1930–1945.
-- Section headings and printed page starts were checked against the uploaded body-page
-- contact sheets covering physical PDF pages 336–385 (printed pages 320–369).
-- source_pdf_page is the 1-based physical PDF page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,336),
 (2,338),
 (3,340),
 (4,341),
 (5,346),
 (6,352),
 (7,356),
 (8,358),
 (9,360),
 (10,361),
 (11,361),
 (12,362),
 (13,364),
 (14,364),
 (15,365)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=12
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;