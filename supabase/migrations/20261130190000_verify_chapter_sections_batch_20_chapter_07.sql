-- Verification batch 20: chapter 7, Hollywood in the Late Silent Era, 1928–1930.
-- Headings were checked against the chapter body in the uploaded Persian PDF,
-- printed pages 191–219. source_pdf_page stores the physical PDF page index.
-- Important correction: the body heading on printed page 196 reads
-- "فیلم‌های پرخرج در اوایل دههٔ ۱۹۲۰"; the earlier OCR/TOC transcription
-- "اواخر دههٔ ۱۹۲۰" was not faithful to the body heading.
begin;
with src(section_order,title_fa,source_pdf_page) as (
 values
 (1,'سینماهای زنجیره‌ای و ساختار صنعت سینما',207),
 (2,'اتحادیهٔ تهیه‌کنندگان و توزیع‌کنندگان فیلم',210),
 (3,'فیلمسازی استودیویی: کارگردان‌ها، ستاره‌ها، ژانرها',211),
 (4,'فیلم‌های پرخرج در اوایل دههٔ ۱۹۲۰',212),
 (5,'ژانرهای بی‌اهمیت اعتبار به دست می‌آورند',216),
 (6,'سرمایه‌گذاری جدید و فیلم‌های پرفروش',221),
 (7,'فیلم‌های ساده و نامتعارف',222),
 (8,'فیلمسازان خارجی در هالیوود',223),
 (9,'لوبیچ در هالیوود',224),
 (10,'اسکاندیناویایی‌ها در هالیوود',225),
 (11,'کارگردان‌های اروپایی در یونیورسال',226),
 (12,'مورناو و تأثیر او بر فاکس',227),
 (13,'تحولات سبک‌شناختی و تکنولوژیک',228),
 (14,'انیمیشن: کاراتر و جذاب‌تر از پیش',230),
 (15,'فیلم‌هایی برای بینندگان آفریقایی-آمریکایی',232),
 (16,'نکته‌ها و پرسش‌ها',234),
 (17,'کشف دوبارهٔ باستر کیتون',234)
)
update public.chapter_sections s
set title_fa=src.title_fa,
    source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=7
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;