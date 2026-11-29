-- Table-of-contents extraction batch 02: chapters 24–26.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF pages 13–14.
-- Titles and printed start pages are transcribed from the Persian contents pages.
-- extraction_status remains ocr_extracted until a human cross-check is completed.

begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (24,1,'سینمای مستند',731,13),
 (24,2,'سینمای مستقیم و میراث آن',731,13),
 (24,3,'فردریک وایزمن و سنت سینمای مستقیم',733,13),
 (24,4,'تردید در واقعیت فیلم مستند',736,13),
 (24,5,'از ساختارگرایی تا تکثرگرایی در سینمای آوانگارد',740,13),
 (24,6,'فیلم ساختاری',741,13),
 (24,7,'واکنش به سینمای ساختاری، بدیل‌های آن',746,13),
 (24,8,'ادغام رسانه‌ها',753,13),
 (24,9,'نکته‌ها و پرسش‌ها',755,13),
 (24,10,'بازاندیشی مفهوم مستند',755,13),
 (24,11,'اندیشهٔ ساختار',756,13),
 (24,12,'آوانگارد و پست‌مدرنیسم',756,13),
 (25,1,'صنعت سینما: رکود و تجدید حیات',759,13),
 (25,2,'فراز و نشیب شرکت‌های بزرگ هالیوود',763,13),
 (25,3,'ورود به دوران ویدئو',765,13),
 (25,4,'مستقل‌های بزرگ و کوچک',768,13),
 (25,5,'پیش به سوی سینمای هنری هالیوود: از ۱۹۶۸ تا نیمهٔ دههٔ ۱۹۷۰',770,13),
 (25,6,'هالیوود نو: از اوایل دههٔ ۱۹۷۰ تا امروز',772,13),
 (25,7,'هالیوود: ادامه دارد',778,13),
 (25,8,'سینمای شخصی در هالیوود',780,13),
 (25,9,'نکته‌ها و پرسش‌ها',785,13),
 (25,10,'کارگردان آمریکایی به مثابهٔ سوپراستار',785,13),
 (25,11,'آگاهی سینمایی و نگهداری میراث سینمایی',785,13),
 (26,1,'اروپای غربی',788,13),
 (26,2,'بحران صنعت سینما',788,13),
 (26,3,'تصویر مسحورکننده',804,13),
 (26,4,'اروپای شرقی و شوروی',809,13),
 (26,5,'اروپای شرقی: از اصلاحات به انقلاب',809,13),
 (26,6,'شوروی: آب شدن یخ‌ها برای همیشه',815,13),
 (26,7,'حوزهٔ حاشیهٔ اقیانوس آرام',820,13),
 (26,8,'صنعت سینماهای ملی و فیلم بین‌المللی نو',820,13),
 (26,9,'استرالیا',820,13),
 (26,10,'زلاند نو',822,14),
 (26,11,'ژاپن',823,14),
 (26,12,'نکته‌ها و پرسش‌ها',827,14),
 (26,13,'سینمای نو آلمان',827,14)
),
ranges as (
 select s.*, c.id as chapter_id,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (
            partition by s.chapter_number order by s.section_order
          ) - 1, c.end_page_printed)
        ) as end_page_printed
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