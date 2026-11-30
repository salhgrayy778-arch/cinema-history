-- Verification batch 19: chapter 6, Soviet Cinema in the 1920s.
-- Headings were cross-checked against the chapter body in the uploaded Persian PDF,
-- printed pages 160–190. source_pdf_page stores the physical PDF page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,176),
 (2,180),
 (3,184),
 (4,184),
 (5,189),
 (6,190),
 (7,201),
 (8,203),
 (9,203),
 (10,204),
 (11,204),
 (12,205)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=6
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;