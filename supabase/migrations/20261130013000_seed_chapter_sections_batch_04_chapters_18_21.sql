-- Table-of-contents extraction batch 04: chapters 18–21.
-- Source: Tarikh_Cinema(1).pdf, scanned PDF pages 11–12.
-- extraction_status remains ocr_extracted until a human cross-check is completed.
begin;
with src(chapter_number,section_order,title_fa,start_page_printed,source_pdf_page) as (
 values
 (18,1,'گرایش‌های عمومی',512,11),
 (18,2,'ژاپن',514,11),
 (18,3,'سینمای بعد از جنگ در حوزهٔ نفوذ شوروی',522,11),
 (18,4,'شوروی: از اوج استالینیسم تا «آب شدن یخ‌ها»',526,11),
 (18,5,'سینمای بعد از جنگ در اروپای شرقی',531,11),
 (18,6,'جمهوری خلق چین',535,11),
 (18,7,'هند',542,11),
 (18,8,'آمریکای لاتین',546,11),
 (18,9,'نکته‌ها و پرسش‌ها',546,11),
 (18,10,'استالین‌زدایی و پاک‌کردن تصویر او از فیلم‌ها',547,11),
 (19,1,'کارگردان به عنوان مؤلف',548,11),
 (19,2,'لوئیس بونوئل (۱۹۰۰–۱۹۸۳)',551,11),
 (19,3,'اینگمار برگمان (۱۹۱۸–۲۰۰۷)',554,11),
 (19,4,'آکیرا کوروساوا (۱۹۱۰–۱۹۹۸)',557,11),
 (19,5,'فدریکو فلینی (۱۹۲۰–۱۹۹۳)',559,11),
 (19,6,'میکل‌آنجلو آنتونیونی (۱۹۱۲–۲۰۰۷)',561,11),
 (19,7,'روبر برسون (۱۹۰۱–۱۹۹۹)',564,11),
 (19,8,'ژاک تاتی (۱۹۰۸–۱۹۸۲)',566,11),
 (19,9,'ساتیا جیت‌رای (۱۹۲۱–۱۹۹۲)',570,11),
 (19,10,'نکته‌ها و پرسش‌ها',572,11),
 (19,11,'تأثیرات مؤلف‌گرایی',572,11),
 (19,12,'مؤلف‌گرایی و سینمای آمریکا',572,11),
 (19,13,'سینمای مدرنیستی دهه‌های ۱۹۵۰ و ۱۹۶۰',574,11),
 (20,1,'نیازهای نوین صنایع فیلمسازی',576,11),
 (20,2,'گرایش‌های فرمال و سبکی',577,11),
 (20,3,'فرانسه: موج نو و سینمای نو',581,11),
 (20,4,'موج نو',581,11),
 (20,5,'سینمای نو فرانسه و موج نو',582,11),
 (20,6,'وقایع‌نگاری فیلم‌های مهم',582,11),
 (20,7,'سینمای نو فرانسه: گروه ساحل چپ',587,11),
 (20,8,'ایتالیا: سینمای جوان و وسترن اسپاگتی',590,11),
 (20,9,'سینمای جوان آلمان',594,11),
 (20,10,'سینمای نو در شوروی و اروپای شرقی',596,12),
 (20,11,'سینمای جوان در شوروی',596,12),
 (20,12,'موج نو در اروپای شرقی',603,12),
 (20,13,'موج نو ژاپن',609,12),
 (20,14,'بریتانیا: سینمای «مطبخی»',613,12),
 (20,15,'سانسور و موج نو فرانسه',616,12),
 (20,16,'نظریه‌های سینمایی جدید',617,12),
 (21,1,'پیش به سوی مستند شخصی',620,12),
 (21,2,'سینمای مستقیم',626,12),
 (21,3,'ایالات متحده: درو و همراهانش',627,12),
 (21,4,'سینمای مستقیم در جامعهٔ دوزبانهٔ کانادا',630,12),
 (21,5,'فرانسه: سینما وریته',631,12),
 (21,6,'سینمای تجربی و آوانگارد',634,12),
 (21,7,'تجرید، کولاژ و بیان شخصی',636,12),
 (21,8,'سینمای زیرزمینی و سینمای مبسوط (Expanded)',649,12),
 (21,9,'نکته‌ها و پرسش‌ها',657,12),
 (21,10,'نوشتن تاریخ سینمای آوانگارد',657,12)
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