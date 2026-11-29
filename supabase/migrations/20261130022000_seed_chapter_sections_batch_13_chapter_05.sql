-- Table-of-contents extraction batch 13: chapter 5, German Cinema in the 1920s.
-- Headings were checked against the printed chapter pages 136–159 of Tarikh_Cinema(1).pdf.
-- Same-page nested headings retain the same printed-page range.
begin;
with src(section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (1,'موقعیت صنعت سینمای آلمان بعد از جنگ جهانی اول',136,6),
 (2,'ژانرها و سبک‌های سینمایی بعد از جنگ در آلمان',138,6),
 (3,'فیلم‌های پرزرق و برق',139,6),
 (4,'جنبش اکسپرسیونیستی در سینمای آلمان',140,6),
 (5,'وقایع‌نگاری سینمای اکسپرسیونیستی آلمان',142,6),
 (6,'کامرشپیل',146,6),
 (7,'فیلم‌های آلمانی در خارج از آلمان',148,6),
 (8,'تغییرات مهم از اواسط تا اواخر دههٔ ۱۹۲۰',149,6),
 (9,'به‌روز شدن تکنولوژیک استودیوهای آلمانی',149,6),
 (10,'پایان تورم',151,6),
 (11,'پایان جنبش اکسپرسیونیستی',153,6),
 (12,'عینیت‌گرایی جدید',154,6),
 (13,'صادرات و سبک سینمایی کلاسیک',156,6),
 (14,'نکته‌ها و پرسش‌ها',156,6),
 (15,'سینمای آلمان و جامعهٔ آلمان',156,6),
 (16,'اکسپرسیونیسم، عینیت‌گرایی نو و هنرهای دیگر',159,6),
 (17,'پی‌نوشت‌ها',159,6)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=5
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