-- Table-of-contents extraction batch 09: chapter 9.
-- Source: Tarikh_Cinema(1).pdf, scanned TOC pages 7–8.
begin;
with src(section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (1,'سینمای ناطق در ایالات متحده',254,7),
 (2,'آلمان با هالیوود درمی‌افتد',260,7),
 (3,'شوروی راه خود را به سوی سینمای ناطق می‌جوید',263,7),
 (4,'رواج صدا در سطح بین‌المللی',265,7),
 (5,'فرانسه',265,7),
 (6,'بریتانیای کبیر',267,7),
 (7,'ژاپن',268,8),
 (8,'تجهیز سالن‌های سینمای جهان به دستگاه‌های صوتی',270,8),
 (9,'گذر از مانع زبان',270,8),
 (10,'نکته‌ها و پرسش‌ها',272,8),
 (11,'فیلمسازان دربارهٔ ورود صدا به سینما چه گفتند',272,8),
 (12,'صدا و بازنگری تاریخ سینما',273,8)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=9
)
insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select chapter_id,section_order,title_fa,start_page_printed,section_end,source_pdf_page,'ocr_extracted',now()
from ranges
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='ocr_extracted',
 updated_at=now();
commit;