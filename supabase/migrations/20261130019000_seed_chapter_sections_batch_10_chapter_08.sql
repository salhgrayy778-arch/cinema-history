-- Table-of-contents extraction batch 10: chapter 8.
-- Source: Tarikh_Cinema(1).pdf, scanned TOC page 7; headings cross-checked against body pages.
-- Only directly legible/verified headings are entered; faint unverified rows are omitted.
begin;
with src(section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (1,'«فیلم یوروپ»',220,7),
 (2,'درصد فیلم‌های به نمایش درآمده به تفکیک کشور مبدأ',223,7),
 (3,'«سبک بین‌المللی»',224,7),
 (4,'تجربه‌های سینمایی بیرون جریان اصلی صنعت فیلمسازی',227,7),
 (5,'گسترش نهادهای «سینمای هنری»',228,7),
 (6,'فیلمسازی دادا',232,7),
 (7,'سوررئالیسم',233,7),
 (8,'مستندهای غنایی: سمفونی شهری',237,7),
 (9,'بریتانیای کبیر',245,7),
 (10,'ایتالیا',245,7),
 (11,'نکته‌ها و پرسش‌ها',248,7)
),
ranges as (
 select s.*,c.id as chapter_id,c.end_page_printed,
        greatest(s.start_page_printed,
          coalesce(lead(s.start_page_printed) over (order by s.section_order)-1,c.end_page_printed)
        ) as section_end
 from src s join public.chapters c on c.chapter_number=8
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