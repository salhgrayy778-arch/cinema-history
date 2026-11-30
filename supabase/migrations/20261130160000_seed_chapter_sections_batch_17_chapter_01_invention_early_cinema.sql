-- Table-of-contents/body-heading extraction batch 17: chapter 1.
-- Invention and the Early Years of Cinema, 1880–1904, printed pages 27–50.
-- Headings are transcribed from the Persian contents page (PDF page 4) and verified
-- against the corresponding body headings in PDF pages 41–64.
-- The main "Invention of Cinema" and "Notes and Questions" entries include subheadings;
-- ranges intentionally overlap where the current schema has no parent/child relation.
begin;
with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'اختراع سینما',27,34,41),
 (2,'پیش‌شرط‌های اختراع سینما',27,27,41),
 (3,'پیش‌آهنگان تصویر متحرک',28,29,42),
 (4,'یک اختراع بین‌المللی',30,34,44),
 (5,'فیلمسازی و نمایش فیلم در نخستین روزهای اختراع سینما',35,36,49),
 (6,'رشد صنعت سینما در فرانسه',37,37,51),
 (7,'گسترش سینما در اقصا نقاط جهان: برخی نمونه‌های شاخص',38,38,52),
 (8,'ژرژ ملی‌یس، جادوگر سینما',39,40,53),
 (9,'انگلستان و مکتب برایتون',41,42,55),
 (10,'ایالات متحده: رقابت و سربلند کردن دوبارهٔ ادیسون',43,47,57),
 (11,'نکته‌ها و پرسش‌ها',48,50,62),
 (12,'شناسایی و حفظ فیلم‌های سال‌های نخستین سینما',48,48,62),
 (13,'تجدید حیات علاقه به سینمای نخستین: کنفرانس برایتون',49,50,63),
 (14,'پی‌نوشت‌ها',50,50,64)
),
target as (
 select s.*,c.id as chapter_id
 from src s join public.chapters c on c.chapter_number=1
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