-- Table-of-contents extraction batch 12: chapter 6, Soviet Cinema in the 1920s.
-- Headings were checked against the printed chapter pages 160–189 of Tarikh_Cinema(1).pdf.
-- Some faint TOC entries on scan page 6 could not be read reliably; only verified headings
-- are entered here. Same-page nested headings retain the same printed-page range.
begin;
with src(section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (1,'روزهای سخت کمونیسم جنگی: ۱۹۱۸–۱۹۲۰',160,6),
 (2,'بهبودی اوضاع اقتصادی تحت شرایط سیاست اقتصادی نو، ۱۹۲۱–۱۹۲۴',164,6),
 (3,'وقایع‌نگاری جنبش مونتاژ در سینمای شوروی',168,6),
 (4,'نسل جدید کارگردان‌ها',168,6),
 (5,'نوشته‌های نظری فیلمسازان جنبش مونتاژ',173,6),
 (6,'فرم و سبک سینمای مونتاژ شوروی',174,6),
 (7,'برنامه پنج ساله و پایان نهضت مونتاژ',185,6),
 (8,'نکته‌ها و پرسش‌ها',187,6),
 (9,'صنعت سینما و سیاست‌گذاری دولتی: تاریخی سردرگم',187,6),
 (10,'جلوه کوله‌شوف',188,6),
 (11,'فرمالیست‌های روس و سینما',188,6),
 (12,'پی‌نوشت‌ها',189,6)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=6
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