-- Verification batch 21: chapter 8, International Trends of the 1920s.
-- Headings and printed page spans were checked against the uploaded PDF body pages.
-- source_pdf_page is the physical PDF page index (1-based), not the printed book page.
-- The body contains an additional bold heading, "برخی کشورهای تولیدکننده کوچک‌تر",
-- on printed page 246; this heading is absent from the damaged TOC scan and is added.
begin;

-- Move the existing final TOC entry to order 12 to make room for the body heading.
update public.chapter_sections s
set section_order=12,
    updated_at=now()
from public.chapters c
where c.chapter_number=8
  and s.chapter_id=c.id
  and s.section_order=11;

with src(section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page) as (
 values
 (1,'«فیلم یوروپ»',220,222,236),
 (2,'درصد فیلم‌های به نمایش درآمده به تفکیک کشور مبدأ',223,223,239),
 (3,'«سبک بین‌المللی»',224,226,240),
 (4,'تجربه‌های سینمایی بیرون جریان اصلی صنعت فیلمسازی',227,227,243),
 (5,'گسترش نهادهای «سینمای هنری»',228,231,244),
 (6,'فیلمسازی دادا',232,232,248),
 (7,'سوررئالیسم',233,236,249),
 (8,'مستندهای غنایی: سمفونی شهری',237,244,253),
 (9,'بریتانیای کبیر',245,245,261),
 (10,'ایتالیا',245,245,261),
 (11,'برخی کشورهای تولیدکننده کوچک‌تر',246,247,262),
 (12,'نکته‌ها و پرسش‌ها',248,253,264)
),
target as (
 select src.*,c.id as chapter_id
 from src join public.chapters c on c.chapter_number=8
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