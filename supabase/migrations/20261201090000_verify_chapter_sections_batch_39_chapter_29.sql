-- Verification batch 39: chapter 29, Toward a Global Film Culture.
-- Source: Tarikh_Cinema(3).pdf, chapter body, printed pages 907–936.
-- The PDF's physical page index is 46 greater than the printed page number
-- throughout this chapter: printed page 907 begins at PDF page 953.
-- The section titles and printed ranges were checked against the chapter TOC
-- and the corresponding body-page headings/contact sheets.
begin;
update public.chapter_sections s
set source_pdf_page = s.start_page_printed + 46,
    extraction_status = 'verified',
    updated_at = now()
from public.chapters c
where s.chapter_id = c.id
  and c.chapter_number = 29
  and s.extraction_status = 'ocr_extracted';
commit;