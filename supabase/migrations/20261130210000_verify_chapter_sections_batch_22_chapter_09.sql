-- Verification batch 22: chapter 9, The Coming of Sound.
-- Headings were cross-checked against the chapter body in the uploaded Persian PDF,
-- printed pages 254–275. source_pdf_page stores the physical PDF page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,270),
 (2,276),
 (3,279),
 (4,281),
 (5,281),
 (6,283),
 (7,284),
 (8,286),
 (9,286),
 (10,288),
 (11,288),
 (12,289)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=9
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;