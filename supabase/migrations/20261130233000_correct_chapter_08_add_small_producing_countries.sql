-- Correction for chapter 8: add the body heading visible on printed page 246.
-- The heading "برخی کشورهای تولیدکننده کوچک‌تر" was omitted from the earlier TOC batch.
-- It is cross-checked against the uploaded PDF body page 246 (physical PDF page 262).
begin;
-- Move the existing notes/questions row first so order 11 is available.
update public.chapter_sections s
set section_order=12,
    start_page_printed=248,
    end_page_printed=253,
    source_pdf_page=264,
    extraction_status='verified',
    updated_at=now()
from public.chapters c
where c.chapter_number=8
  and s.chapter_id=c.id
  and s.title_fa='نکته‌ها و پرسش‌ها';

update public.chapter_sections s
set end_page_printed=245,
    updated_at=now()
from public.chapters c
where c.chapter_number=8
  and s.chapter_id=c.id
  and s.section_order=10;

insert into public.chapter_sections
 (chapter_id,section_order,title_fa,start_page_printed,end_page_printed,source_pdf_page,extraction_status,updated_at)
select c.id,11,'برخی کشورهای تولیدکننده کوچک‌تر',246,247,262,'verified',now()
from public.chapters c
where c.chapter_number=8
on conflict (chapter_id,section_order) do update set
 title_fa=excluded.title_fa,
 start_page_printed=excluded.start_page_printed,
 end_page_printed=excluded.end_page_printed,
 source_pdf_page=excluded.source_pdf_page,
 extraction_status='verified',
 updated_at=now();
commit;