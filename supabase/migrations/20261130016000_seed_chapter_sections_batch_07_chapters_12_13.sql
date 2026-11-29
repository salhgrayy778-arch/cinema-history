-- Table-of-contents extraction batch 07: chapters 12–13.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF page 9.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (12,1,'اتحاد شوروی: رئالیسم سوسیالیستی و جنگ جهانی دوم',320,9),
 (12,2,'فیلم‌های اوائل دههٔ ۱۹۳۰',322,9),
 (12,3,'نظریهٔ رئالیسم سوسیالیستی',324,9),
 (12,4,'ژانر اصلی رئالیسم سوسیالیستی',325,9),
 (12,5,'سینمای شوروی در زمان جنگ',330,9),
 (12,6,'سینمای آلمان تحت حکومت نازی‌ها',336,9),
 (12,7,'حکومت نازی‌ها و صنعت سینما',340,9),
 (12,8,'فیلم‌های دورهٔ نازی‌ها',342,9),
 (12,9,'بعد از سینمای نازی',344,9),
 (12,10,'ایتالیا: تبلیغات سیاسی در برابر سرگرمی',345,9),
 (12,11,'گرایش‌های صنعت سینما',345,9),
 (12,12,'سینمای سرگرم‌کننده',346,9),
 (12,13,'یک رئالیسم نو؟',348,9),
 (12,14,'نکته‌ها و پرسش‌ها',348,9),
 (12,15,'مورد لنی ریفنشتال',349,9),
 (13,1,'صنعت سینما و فیلمسازی در دههٔ ۱۹۳۰',370,9),
 (13,2,'رئالیسم شاعرانه',375,9),
 (13,3,'میان‌پرده‌ای کوتاه: جبههٔ خلق',379,9),
 (13,4,'فیلمسازی در فرانسهٔ اشغال‌شده و حکومت ویشی',383,9),
 (13,5,'اوضاع صنعت فیلمسازی',383,9),
 (13,6,'فیلم‌های دوران اشغال',386,9),
 (13,7,'نکته‌ها و پرسش‌ها',390,9),
 (13,8,'احیای توجه به فیلم‌های جبههٔ خلق',390,9)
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