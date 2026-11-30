-- Table-of-contents/body-heading extraction batch 16: chapter 2.
-- International Expansion of Cinema, 1905–1912, printed pages 51–80.
-- Section titles and printed page numbers are transcribed from the Persian contents page
-- (PDF page 5) and checked against the corresponding body headings in PDF pages 65–91.
-- The main "Film Production in Europe" and "Notes and Questions" entries contain nested
-- headings; page ranges intentionally overlap because the current schema is flat.
begin;
with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'تولید فیلم در اروپا',51,55,65),
 (2,'فرانسه',51,52,65),
 (3,'ایتالیا',53,54,67),
 (4,'دانمارک',55,55,69),
 (5,'کشورهای دیگر',56,56,70),
 (6,'مبارزه برای گسترش صنعت فیلمسازی آمریکا',56,56,70),
 (7,'رونق نیکلودئون‌ها',57,58,71),
 (8,'شرکت «موشن پیکچر پتنت کمپانی» در برابر مستقل‌ها',59,60,73),
 (9,'فشارهای اجتماعی و خودسانسوری',61,61,75),
 (10,'صعود فیلم داستانی',62,62,76),
 (11,'نظام ستاره‌ای',63,63,77),
 (12,'پس به سوی هالیوود',64,64,78),
 (13,'جستجوی امکانات تازه در زمینهٔ سبک فیلم',65,65,79),
 (14,'میان‌نوشته‌ها',66,66,80),
 (15,'آغاز «سیستم تدوین تداومی»',67,70,81),
 (16,'جای دوربین و بازیگری',71,73,85),
 (17,'طراحی صحنه و نورپردازی',74,74,88),
 (18,'یک سبک بین‌المللی',74,76,88),
 (19,'نکته‌ها و پرسش‌ها',77,80,91),
 (20,'اهمیت گریفیت در تکامل سبک فیلم',77,80,91)
),
target as (
 select s.*,c.id as chapter_id
 from src s join public.chapters c on c.chapter_number=2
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