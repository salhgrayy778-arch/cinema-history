-- Table-of-contents extraction batch 08: chapter 10.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF page 8.
-- Only legible headings are entered. Remaining low-resolution entries around pp. 302–308
-- are intentionally not guessed and remain for a second visual verification pass.
begin;
with src(section_order,title_fa,start_page_printed) as (
 values
 (1,'ساختار جدید صنعت سینما',276),
 (2,'اوضاع نمایش در سال‌های ۱۹۳۰',281),
 (3,'تداوم نوآوری‌ها در هالیوود',283),
 (4,'ضبط صدا',283),
 (5,'حرکت دوربین',285),
 (6,'تکنیک کالر',285),
 (7,'جلوه‌های ویژه',286),
 (8,'سبک‌های فیلم‌برداری',288),
 (9,'کارگردان‌های مهم',289),
 (10,'نسل قدیم',289),
 (11,'کارگردان‌های جدید',293),
 (12,'کارگردان‌های مهاجر',295),
 (13,'نوآوری‌ها و تحولات در زمینهٔ ژانر',296),
 (14,'موزیکال',296),
 (15,'کمدی‌های خل‌بازی',297),
 (16,'سینمای وحشت',299),
 (17,'سینمای اجتماعی',300),
 (18,'فیلم گانگستری',301),
 (19,'فیلم نوآر',302)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=10
)
insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select chapter_id,section_order,title_fa,start_page_printed,section_end,8,'ocr_extracted',now()
from ranges
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='ocr_extracted',
 updated_at=now();
commit;