-- Verification batch 35: chapter 25, The Rise and Fall of Hollywood since the 1960s.
-- TOC entries were cross-checked against the chapter body in the uploaded PDF.
-- The PDF's physical pagination includes inserted illustration plates; source_pdf_page
-- therefore uses the inspected physical 1-based page index, not a constant offset.
-- Printed range: 759–787.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,803),
 (2,807),
 (3,809),
 (4,812),
 (5,814),
 (6,816),
 (7,822),
 (8,824),
 (9,829),
 (10,829),
 (11,829)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=25
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;