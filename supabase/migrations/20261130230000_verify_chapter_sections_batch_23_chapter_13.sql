-- Verification batch 23: chapter 13, France 1930–1945.
-- TOC entries were checked against the uploaded PDF body, printed pages 370–391.
-- source_pdf_page is the physical 1-based page index in the uploaded PDF.
begin;
with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'صنعت سینما و فیلمسازی در دههٔ ۱۹۳۰',370,374,389),
 (2,'رئالیسم شاعرانه',375,378,395),
 (3,'میان‌پرده‌ای کوتاه: جبههٔ خلق',379,382,399),
 (4,'فیلمسازی در فرانسهٔ اشغال‌شده و حکومت ویشی',383,383,403),
 (5,'اوضاع صنعت فیلمسازی',383,385,403),
 (6,'فیلم‌های دوران اشغال',386,389,406),
 (7,'نکته‌ها و پرسش‌ها',390,390,410),
 (8,'احیای توجه به فیلم‌های جبههٔ خلق',390,391,410)
),
target as (
 select src.*,c.id as chapter_id
 from src join public.chapters c on c.chapter_number=13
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