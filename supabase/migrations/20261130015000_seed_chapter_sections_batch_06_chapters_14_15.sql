-- Table-of-contents extraction batch 06: chapters 14–15.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF pages 9–10.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (14,1,'گسترش سینمای سیاسی',392,9),
 (14,2,'ایالات متحده',393,9),
 (14,3,'آلمان',394,9),
 (14,4,'بلژیک و هلند',395,9),
 (14,5,'بریتانیای کبیر',396,9),
 (14,6,'فیلمسازی چپ در مقیاس بین‌المللی در اواخر دههٔ ۱۹۳۰',397,9),
 (14,7,'مستندهای تحت حمایت دولت و شرکت‌های بزرگ',398,9),
 (14,8,'ایالات متحده',398,9),
 (14,9,'بریتانیای کبیر',399,9),
 (14,10,'یک مورد استثنایی: رابرت فلاهرتی در بریتنی',400,9),
 (14,11,'مستندهای زمان جنگ',403,9),
 (14,12,'کارگردان‌های هالیوود و جنگ',404,9),
 (14,13,'بریتانیای کبیر',406,9),
 (14,14,'آلمان و شوروی',409,9),
 (14,15,'روایت‌های تجربی و فیلم‌های تغزلی',410,9),
 (15,1,'تأثیر سیاسی جنگ سرد بر هالیوود',422,10),
 (15,2,'سقوط نظام استودیویی هالیوود',423,10),
 (15,3,'حکم پارامونت',424,10),
 (15,4,'دگرگونی شیوهٔ زندگی و سرگرمی‌های رقیب',425,10),
 (15,5,'پرده‌های عریض‌تر و رنگین‌تر',426,10),
 (15,6,'قدرت گرفتن مستقل‌ها',430,10),
 (15,7,'سینماهای هنری و درایو-این‌ها',435,10),
 (15,8,'چالش‌هایی با سانسور',437,10),
 (15,9,'هالیوود خود را با تلویزیون تطبیق می‌دهد',440,10),
 (15,10,'داستان‌ها، سبک‌ها و ژانرها',443,10),
 (15,11,'اهمیت فزایندهٔ ژانرها',447,10),
 (15,12,'کارگردان‌های مهم: نسل‌های گوناگون',456,10),
 (15,13,'نکته‌ها و پرسش‌ها',456,10),
 (15,14,'فرمت‌های پردهٔ عریض در تاریخ آیندهٔ سینما',457,10),
 (15,15,'فیلم‌های بهره‌کش و کارشناسان خبره («فیلم‌های عجیب و غریب»)',457,10)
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