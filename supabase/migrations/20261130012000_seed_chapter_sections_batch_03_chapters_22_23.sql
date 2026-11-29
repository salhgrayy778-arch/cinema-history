-- Table-of-contents extraction batch 03: chapters 22–23.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF pages 12–13.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (22,1,'صنایع تولید انبوه و رشد هنگ‌کنگ',663,12),
 (22,2,'برزیل: سینما نوو',667,12),
 (22,3,'فیلمسازی سیاسی در جهان سوم',671,12),
 (22,4,'آمریکای لاتین',674,12),
 (22,5,'سینمای آفریقای سیاه',688,12),
 (22,6,'چین: سینما و انقلاب فرهنگی پرولتری',690,12),
 (22,7,'نکته‌ها و پرسش‌ها',694,12),
 (22,8,'تعریف سینمای انقلابی جهان سوم',694,12),
 (23,1,'اروپای شرقی و شوروی',696,12),
 (23,2,'بهار پراگ و پیامدهای آن',696,12),
 (23,3,'نارضایتی و رکود در شوروی',700,12),
 (23,4,'سینمای سیاسی در غرب',702,12),
 (23,5,'سینمای متعهد: تولید جمعی و فیلم‌های مبارزاتی',706,12),
 (23,6,'مدرنیسم سیاسی',710,12),
 (23,7,'برشت و مدرنیسم سیاسی',711,12),
 (23,8,'سیاسی شدن سینمای روایی تجاری و فیلم‌های هنری',719,12),
 (23,9,'سینمای نو در آلمان غربی',721,13),
 (23,10,'جناح سیاسی',721,13),
 (23,11,'نکته‌ها و پرسش‌ها',723,13),
 (23,12,'مطالعات سینمایی و نظریه‌های سینمایی جدید',726,13)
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