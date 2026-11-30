-- Verification batch 24: chapter 11, Other Studio Systems.
-- Headings were cross-checked against the chapter body in the uploaded Persian PDF,
-- printed pages 310–319. source_pdf_page stores the physical PDF page index.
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