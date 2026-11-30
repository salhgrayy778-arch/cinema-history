-- Verification batch 29: chapter 19, The Art Cinema and the Auteur.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- Printed range: 548–575. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,568),
 (2,571),
 (3,574),
 (4,577),
 (5,579),
 (6,581),
 (7,584),
 (8,586),
 (9,590),
 (10,592),
 (11,592),
 (12,592),
 (13,594)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=19
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;