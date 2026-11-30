-- Table-of-contents/body-heading extraction batch 15: chapter 3.
-- National Cinemas, Hollywood Classicism, and World War I, printed pages 81–114.
-- Persian headings below were read from the chapter body in Tarikh_Cinema(1).pdf.
-- The contents scan is damaged in this region, so body-page headings were used as the
-- primary source. Country names and thematic subheads are flat study entries; some ranges
-- overlap because the schema has no parent_section_id yet.
begin;
with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'تسخیر بازارهای جهان از سوی آمریکا',81,82,95),
 (2,'پیدایش سینماهای ملی',83,96,97),
 (3,'آلمان',83,84,97),
 (4,'ایتالیا',85,85,99),
 (5,'روسیه',86,87,100),
 (6,'فرانسه',88,88,102),
 (7,'روزهای کوتاه شکوفایی سریال',89,90,103),
 (8,'کشورهای اسکاندیناوی',91,96,105),
 (9,'سینمای کلاسیک هالیوود',97,97,111),
 (10,'پیش به سوی نظام استودیویی',98,99,112),
 (11,'فیلمسازی در هالیوود در سال ۱۹۱۰',100,101,114),
 (12,'فیلم‌ها و فیلمسازان',102,106,116),
 (13,'انیمیشن',107,107,121),
 (14,'کشورهای تولیدکنندهٔ کوچک‌تر',108,109,122),
 (15,'نکته‌ها و پرسش‌ها',110,110,124),
 (16,'کشف دوبارهٔ دههٔ ۱۹۱۰ همچنان ادامه دارد',110,110,124),
 (17,'پی‌نوشت‌ها',111,114,125)
),
target as (
 select s.*,c.id as chapter_id
 from src s join public.chapters c on c.chapter_number=3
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