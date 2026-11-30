-- Table-of-contents and body-heading extraction batch 14: chapter 4.
-- French Cinema in the 1920s, printed pages 115–135.
-- First two headings are transcribed from the Persian contents page (PDF page 5).
-- Additional bold subheadings were checked directly against the chapter body:
-- PDF pages 133, 136, 137, 145 and 148.
-- Same-page ranges can overlap because the current table stores a flat section list.
begin;
with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'صنعت سینمای فرانسه بعد از جنگ جهانی نخست',115,117,5),
 (2,'ژانرهای اصلی سال‌های بعد از جنگ',118,118,5),
 (3,'جنبش امپرسیونیستی فرانسه',119,120,133),
 (4,'رابطهٔ امپرسیونیست‌ها با صنعت سینما',119,121,133),
 (5,'نظریهٔ امپرسیونیستی سینما',122,122,136),
 (6,'خصوصیات فرمال فیلم‌های امپرسیونیستی',123,130,137),
 (7,'پایان امپرسیونیسم فرانسه',131,133,145),
 (8,'نکته‌ها و پرسش‌ها',134,135,148),
 (9,'نظریهٔ سینمای امپرسیونیستی فرانسه و نقد فیلم',134,134,148),
 (10,'کار مرمت فیلم ناپلئون',134,135,148)
),
target as (
 select s.*,c.id as chapter_id
 from src s join public.chapters c on c.chapter_number=4
)
insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,'verified',now()
from target
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='verified',
 updated_at=now();
commit;