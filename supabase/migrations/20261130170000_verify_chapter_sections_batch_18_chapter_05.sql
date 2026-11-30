-- Verification batch 18: chapter 5, German Cinema in the 1920s.
-- Headings were cross-checked against the contents page and the chapter body
-- in the uploaded 1053-page Persian PDF, printed pages 136–159.
-- source_pdf_page is the physical PDF page index, not the printed book page.
-- The Kammerspiel entry retains the TOC range 146–147; its standalone body
-- heading is visible on printed page 147.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,150),
 (2,152),
 (3,153),
 (4,156),
 (5,158),
 (6,163),
 (7,164),
 (8,165),
 (9,165),
 (10,167),
 (11,169),
 (12,170),
 (13,172),
 (14,172),
 (15,172),
 (16,175),
 (17,175)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=5
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;