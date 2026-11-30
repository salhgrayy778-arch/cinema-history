-- Verification batch 22: chapter 11, Other Studio Systems.
-- The four TOC entries were checked against the uploaded PDF body, printed pages 310–319.
-- source_pdf_page is the physical PDF page index (1-based), not the printed book page.
-- The TOC labels are retained as the database's canonical section names; the British
-- body page uses the heading "استودیوهای بریتانیا" and the Japan body page has a
-- more specific bold subheading, but these do not replace the TOC's broader entries.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,326),
 (2,326),
 (3,331),
 (4,335)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=11
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;