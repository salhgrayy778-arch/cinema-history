-- Table-of-contents extraction batch 05: chapters 16–17.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF pages 10–11.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (16,1,'شرایط سال‌های بعد از جنگ',458,10),
 (16,2,'صنعت سینما و فرهنگ سینمایی',459,10),
 (16,3,'آلمان غربی: «پاپاس کینو»',460,10),
 (16,4,'مقاومت در برابر سلطهٔ آمریکا',461,10),
 (16,5,'بازگشت مدرنیسم',467,10),
 (16,6,'ایتالیا: نئورئالیسم و بعد از آن',467,10),
 (16,7,'بهار ایتالیا',468,10),
 (16,8,'نئورئالیسم و بعد از آن: وقایع‌نگاری رویدادها و آثار برگزیده',471,10),
 (16,9,'نوآوری‌های روایی',475,10),
 (16,10,'بعد از نئورئالیسم',479,10),
 (16,11,'نئورئالیسم اسپانیایی؟',482,10),
 (16,12,'نکته‌ها و پرسش‌ها',484,10),
 (16,13,'مشاجراتی پیرامون نئورئالیسم',484,10),
 (17,1,'سینمای فرانسه در سال‌های بعد از جنگ',487,10),
 (17,2,'بهبودی اوضاع صنعت سینما',487,10),
 (17,3,'سینمای «سنت کیفیت»',490,10),
 (17,4,'بازگشت کارگردان‌های قدیمی',492,10),
 (17,5,'کارگردان‌های مستقل جدید',497,10),
 (17,6,'احیای سینمای اسکاندیناوی',501,11),
 (17,7,'انگلستان: کیفیت و کمدی',502,11),
 (17,8,'نکته‌ها و پرسش‌ها',507,11),
 (17,9,'نظریه‌پردازی سینمایی در فرانسه بعد از جنگ',508,11),
 (17,10,'تولد دوباره پاول-پرسبرگر',511,11)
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