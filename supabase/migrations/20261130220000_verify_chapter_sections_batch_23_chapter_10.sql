-- Verification batch 23: chapter 10, The Hollywood Studio System, 1930–1945.
-- Headings were cross-checked against the chapter body in the uploaded Persian PDF,
-- printed pages 276–309. source_pdf_page stores the physical PDF page index.
-- Correction: printed page 302 has the body heading "فیلم نوآر", not "فیلم وسترن".
begin;
with src(section_order,title_fa,source_pdf_page) as (
 values
 (1,'ساختار جدید صنعت سینما',292),
 (2,'اوضاع نمایش در سال‌های ۱۹۳۰',297),
 (3,'تداوم نوآوری‌ها در هالیوود',299),
 (4,'ضبط صدا',299),
 (5,'حرکت دوربین',301),
 (6,'تکنیک کالر',301),
 (7,'جلوه‌های ویژه',302),
 (8,'سبک‌های فیلم‌برداری',304),
 (9,'کارگردان‌های مهم',305),
 (10,'نسل قدیم',305),
 (11,'کارگردان‌های جدید',309),
 (12,'کارگردان‌های مهاجر',311),
 (13,'نوآوری‌ها و تحولات در زمینهٔ ژانر',312),
 (14,'موزیکال',312),
 (15,'کمدی‌های خل‌بازی',313),
 (16,'سینمای وحشت',315),
 (17,'سینمای اجتماعی',316),
 (18,'فیلم گانگستری',317),
 (19,'فیلم نوآر',318),
 (20,'فیلم خانوادگی',319),
 (21,'نکته‌ها و پرسش‌ها',324),
 (22,'کشف دوبارهٔ سینمای ژاپن',324)
)
update public.chapter_sections s
set title_fa=src.title_fa,
    source_pdf_page=src.source_pdf_page,
    extraction_status='verified',
    updated_at=now()
from src
join public.chapters c on c.chapter_number=10
where s.chapter_id=c.id
  and s.section_order=src.section_order;
commit;