-- Table-of-contents extraction batch 08: chapters 10–11.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF page 8.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (10,1,'ساختار جدید صنعت سینما',276,8),
 (10,2,'اوضاع نمایش در سال‌های ۱۹۳۰',281,8),
 (10,3,'تداوم نوآوری‌ها در هالیوود',283,8),
 (10,4,'ضبط صدا',283,8),
 (10,5,'حرکت دوربین',285,8),
 (10,6,'تکنیک کالر',285,8),
 (10,7,'جلوه‌های ویژه',286,8),
 (10,8,'سبک‌های فیلمبرداری',288,8),
 (10,9,'کارگردان‌های مهم',289,8),
 (10,10,'نسل قدیم',289,8),
 (10,11,'کارگردان‌های جدید',293,8),
 (10,12,'کارگردان‌های مهاجر',295,8),
 (10,13,'نوآوری‌ها و تحولات در زمینهٔ ژانر',296,8),
 (10,14,'موزیکال',296,8),
 (10,15,'کمدی‌های خل‌بازی',297,8),
 (10,16,'سینمای وحشت',299,8),
 (10,17,'سینمای اجتماعی',300,8),
 (10,18,'فیلم گانگستری',301,8),
 (10,19,'فیلم وسترن',302,8),
 (10,20,'فیلم خانوادگی',303,8),
 (10,21,'نکته‌ها و پرسش‌ها',308,8),
 (10,22,'کشف دوبارهٔ سینمای ژاپن',308,8),
 (11,1,'سینمای بریتانیا',310,8),
 (11,2,'فیلم‌های بریتانیایی: سهمیه و فشارهای دیگر',310,8),
 (11,3,'فرانسه',315,8),
 (11,4,'ژاپن',319,8)
),
ranges as (
 select s.*,c.id as chapter_id,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (
            partition by s.chapter_number order by s.section_order
          )-1,c.end_page_printed)) as end_page_printed
 from src s join public.chapters c on c.chapter_number=s.chapter_number
)
insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,'ocr_extracted',now()
from ranges
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='ocr_extracted',
 updated_at=now();
commit;