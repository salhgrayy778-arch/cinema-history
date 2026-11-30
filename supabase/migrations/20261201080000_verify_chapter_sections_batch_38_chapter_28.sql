-- Verification batch 38: chapter 28, American Cinema and the Entertainment Industry: The 1980s and After.
-- TOC entries were cross-checked against the chapter body in the uploaded PDF.
-- Printed range: 867–906. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,908),
 (2,911),
 (3,912),
 (4,914),
 (5,916),
 (6,918),
 (7,919),
 (8,920),
 (9,922),
 (10,922),
 (11,924),
 (12,928),
 (13,931),
 (14,932),
 (15,934),
 (16,935),
 (17,935),
 (18,939),
 (19,944),
 (20,944),
 (21,945)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=28
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;