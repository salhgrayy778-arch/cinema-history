-- Verification batch 30: chapter 20, New Waves and Young Cinemas, 1967–1985.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 576–619. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,596),
 (2,597),
 (3,601),
 (4,601),
 (5,602),
 (6,602),
 (7,607),
 (8,610),
 (9,614),
 (10,616),
 (11,616),
 (12,623),
 (13,629),
 (14,633),
 (15,636),
 (16,637)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=20
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;