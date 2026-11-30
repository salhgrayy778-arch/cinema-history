-- Verification batch 37: chapter 27, New Cinemas in Developing Countries since the 1970s.
-- TOC entries were cross-checked against the chapter opener and body pages in the uploaded PDF.
-- The preceding chapter's endnotes add a physical PDF page; chapter 27 begins on physical
-- page 873 at printed page 832. source_pdf_page is the physical 1-based page index.
begin;
with src(section_order,source_pdf_page) as (
 values
 (1,873),
 (2,873),
 (3,873),
 (4,875),
 (5,876),
 (6,877),
 (7,878),
 (8,879),
 (9,883),
 (10,884),
 (11,886),
 (12,889),
 (13,891),
 (14,894),
 (15,896),
 (16,896),
 (17,897),
 (18,898),
 (19,898),
 (20,900),
 (21,901),
 (22,902),
 (23,905),
 (24,905),
 (25,905)
)
update public.chapter_sections s
set source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=27
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;