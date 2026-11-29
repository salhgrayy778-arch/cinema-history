-- Table-of-contents extraction batch 11: chapter 7.
-- Source: Tarikh_Cinema(1).pdf, scanned TOC page 7.
begin;
with src(section_order,title_fa,start_page_printed) as (
 values
 (1,'سینماهای زنجیره‌ای و ساختار صنعت سینما',191),
 (2,'اتحادیهٔ تهیه‌کنندگان و توزیع‌کنندگان فیلم',194),
 (3,'فیلمسازی استودیویی: کارگردان‌ها، ستاره‌ها، ژانرها',195),
 (4,'فیلم‌های پرخرج در اواخر دههٔ ۱۹۲۰',196),
 (5,'ژانرهای بی‌اهمیت اعتبار به دست می‌آورند',200),
 (6,'سرمایه‌گذاری جدید و فیلم‌های پرفروش',205),
 (7,'فیلم‌های ساده و نامتعارف',206),
 (8,'فیلمسازان خارجی در هالیوود',207),
 (9,'لوبیچ در هالیوود',208),
 (10,'اسکاندیناویایی‌ها در هالیوود',209),
 (11,'کارگردان‌های اروپایی در یونیورسال',210),
 (12,'مورناو و تأثیر او بر فاکس',211),
 (13,'تحولات سبک‌شناختی و تکنولوژیک',212),
 (14,'انیمیشن: کاراتر و جذاب‌تر از پیش',214),
 (15,'فیلم‌هایی برای بینندگان آفریقایی-آمریکایی',216),
 (16,'نکته‌ها و پرسش‌ها',218),
 (17,'کشف دوبارهٔ باستر کیتون',218)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=7
)
insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select chapter_id,section_order,title_fa,start_page_printed,section_end,7,'ocr_extracted',now()
from ranges
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='ocr_extracted',
 updated_at=now();
commit;