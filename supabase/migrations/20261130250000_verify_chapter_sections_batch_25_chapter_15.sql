-- Verification batch 25: chapter 15, American Cinema after the War, 1946–1967.
-- TOC entries were cross-checked against the uploaded PDF body, printed pages 422–457.
-- source_pdf_page is the physical 1-based page index in the uploaded PDF.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,442),
 (2,443),
 (3,444),
 (4,445),
 (5,446),
 (6,450),
 (7,455),
 (8,457),
 (9,460),
 (10,463),
 (11,467),
 (12,476),
 (13,476),
 (14,477),
 (15,477)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=15
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;