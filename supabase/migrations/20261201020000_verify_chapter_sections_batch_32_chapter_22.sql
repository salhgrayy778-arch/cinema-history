-- Verification batch 32: chapter 22, Third World Cinema in the 1960s and 1970s.
-- TOC entries were cross-checked against the chapter body in the uploaded PDF.
-- Printed range: 663–695. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,683),
 (2,687),
 (3,691),
 (4,694),
 (5,708),
 (6,710),
 (7,714),
 (8,714)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=22
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;