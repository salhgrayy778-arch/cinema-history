-- Reconcile printed pagination for chapters 11–12 against the uploaded PDF.
-- The TOC/body scan shows chapter 11 continues through printed page 337.
-- Chapter 12 opens on printed page 338 and ends on page 369; chapter 13 begins at 370.
-- The earlier OCR batch misread several Persian page numerals in the chapter 12 TOC.
-- source_pdf_page is the physical 1-based page index in the 1053-page PDF.
begin;

update public.chapters
set end_page_printed=337,
    updated_at=now()
where chapter_number=11;

update public.chapters
set start_page_printed=338,
    end_page_printed=369,
    updated_at=now()
where chapter_number=12;

update public.chapter_sections s
set end_page_printed=337,
    updated_at=now()
from public.chapters c
where c.chapter_number=11
  and s.chapter_id=c.id
  and s.section_order=4;

with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'اتحاد شوروی: رئالیسم سوسیالیستی و جنگ جهانی دوم',338,338,356),
 (2,'فیلم‌های اوائل دههٔ ۱۹۳۰',339,339,357),
 (3,'نظریهٔ رئالیسم سوسیالیستی',339,341,357),
 (4,'ژانر اصلی رئالیسم سوسیالیستی',342,346,360),
 (5,'سینمای شوروی در زمان جنگ',347,349,367),
 (6,'سینمای آلمان تحت حکومت نازی‌ها',350,351,370),
 (7,'حکومت نازی‌ها و صنعت سینما',352,353,372),
 (8,'فیلم‌های دورهٔ نازی‌ها',354,358,374),
 (9,'بعد از سینمای نازی',359,359,379),
 (10,'ایتالیا: تبلیغات سیاسی در برابر سرگرمی',360,360,380),
 (11,'گرایش‌های صنعت سینما',360,361,380),
 (12,'سینمای سرگرم‌کننده',362,363,382),
 (13,'یک رئالیسم نو؟',364,366,384),
 (14,'نکته‌ها و پرسش‌ها',367,367,387),
 (15,'مورد لنی ریفنشتال',367,369,387)
),
target as (
 select src.*,c.id as chapter_id
 from src join public.chapters c on c.chapter_number=12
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