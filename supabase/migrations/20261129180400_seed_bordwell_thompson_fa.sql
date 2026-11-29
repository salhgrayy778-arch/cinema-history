-- Canonical seed for the Persian Film History edition used by the study notebook.
-- Source of truth for the 29 chapter records already loaded into the live Supabase catalog.
-- Printed pagination: introduction 1-26; chapters 1-29, pages 27-936; conclusion 937-946.
-- The PDF file count (1053) is not the printed-page count (946).

begin;

update public.books
set printed_page_count = 946,
    pdf_page_count = 1053,
    translator = 'روبرت صافاریان',
    edition_label = 'ترجمهٔ فارسی؛ ۹۴۶ صفحه از مقدمه تا پایان نتیجه‌گیری',
    source_file_name = 'Tarikh_Cinema(1).pdf'
where slug = 'bordwell-thompson-film-history-fa';

insert into public.chapters
  (book_slug, chapter_number, part_title_fa, title_fa,
   start_page_printed, end_page_printed, historical_period,
   verification_status, updated_at)
values
('bordwell-thompson-film-history-fa',1,'بخش یکم: نخستین سالیان سینما','اختراع و سالیان آغازین سینما (۱۸۹۰–۱۹۰۴)',27,50,'۱۸۹۰–۱۹۰۴','verified',now()),
('bordwell-thompson-film-history-fa',2,'بخش یکم: نخستین سالیان سینما','گسترش بین‌المللی سینما (۱۹۰۵–۱۹۱۲)',51,80,'۱۹۰۵–۱۹۱۲','verified',now()),
('bordwell-thompson-film-history-fa',3,'بخش یکم: نخستین سالیان سینما','سینماهای ملی، کلاسیک‌سازی هالیوود و جنگ جهانی نخست (۱۹۱۳–۱۹۱۹)',81,114,'۱۹۱۳–۱۹۱۹','verified',now()),
('bordwell-thompson-film-history-fa',4,'بخش دوم: آخرین دورهٔ سینمای صامت (۱۹۱۹–۱۹۲۹)','سینمای فرانسه در دههٔ ۱۹۲۰',115,125,'دههٔ ۱۹۲۰','verified',now()),
('bordwell-thompson-film-history-fa',5,'بخش دوم: آخرین دورهٔ سینمای صامت (۱۹۱۹–۱۹۲۹)','سینمای آلمان در دههٔ ۱۹۲۰',126,139,'دههٔ ۱۹۲۰','verified',now()),
('bordwell-thompson-film-history-fa',6,'بخش دوم: آخرین دورهٔ سینمای صامت (۱۹۱۹–۱۹۲۹)','سینمای شوروی در دههٔ ۱۹۲۰',140,190,'دههٔ ۱۹۲۰','verified',now()),
('bordwell-thompson-film-history-fa',7,'بخش دوم: آخرین دورهٔ سینمای صامت (۱۹۱۹–۱۹۲۹)','هالیوود در واپسین سال‌های سینمای صامت (۱۹۲۸–۱۹۳۰)',191,219,'۱۹۲۸–۱۹۳۰','verified',now()),
('bordwell-thompson-film-history-fa',8,'بخش دوم: آخرین دورهٔ سینمای صامت (۱۹۱۹–۱۹۲۹)','روندهای بین‌المللی سال‌های ۱۹۲۰',220,253,'دههٔ ۱۹۲۰','verified',now()),
('bordwell-thompson-film-history-fa',9,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','آغاز سینمای ناطق',254,275,'گذار به سینمای ناطق','verified',now()),
('bordwell-thompson-film-history-fa',10,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','سیستم استودیویی هالیوود (۱۹۳۰–۱۹۴۵)',276,309,'۱۹۳۰–۱۹۴۵','verified',now()),
('bordwell-thompson-film-history-fa',11,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','نظام‌های استودیویی دیگر',310,319,'۱۹۳۰–۱۹۴۵','verified',now()),
('bordwell-thompson-film-history-fa',12,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','سینما و دولت: شوروی، آلمان و ایتالیا (۱۹۳۰–۱۹۴۵)',320,369,'۱۹۳۰–۱۹۴۵','verified',now()),
('bordwell-thompson-film-history-fa',13,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','فرانسه (۱۹۳۰–۱۹۴۵): رئالیسم شاعرانه، جبههٔ خلق و اشغال',370,391,'۱۹۳۰–۱۹۴۵','verified',now()),
('bordwell-thompson-film-history-fa',14,'بخش سوم: توسعهٔ سینمای ناطق (۱۹۲۶–۱۹۴۵)','چپ‌گرایان، سینمای مستند و سینمای تجربی (۱۹۲۹–۱۹۴۵)',392,421,'۱۹۲۹–۱۹۴۵','verified',now()),
('bordwell-thompson-film-history-fa',15,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای آمریکا بعد از جنگ (۱۹۴۶–۱۹۶۷)',422,457,'۱۹۴۶–۱۹۶۷','verified',now()),
('bordwell-thompson-film-history-fa',16,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای اروپا بعد از جنگ: نئورئالیسم و جریان‌های دیگر',458,486,'دورهٔ پس از جنگ','verified',now()),
('bordwell-thompson-film-history-fa',17,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای اروپا بعد از جنگ: فرانسه، اسکاندیناوی و بریتانیا',487,511,'دورهٔ پس از جنگ','verified',now()),
('bordwell-thompson-film-history-fa',18,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای بعد از جنگ فراسوی غرب',512,547,'دورهٔ پس از جنگ','verified',now()),
('bordwell-thompson-film-history-fa',19,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای هنری و اندیشهٔ «مؤلف»',548,575,'سینمای هنری پس از جنگ','verified',now()),
('bordwell-thompson-film-history-fa',20,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','موج‌های نو و سینماهای جوان (۱۹۶۷–۱۹۸۵)',576,619,'۱۹۶۷–۱۹۸۵','verified',now()),
('bordwell-thompson-film-history-fa',21,'بخش چهارم: دورهٔ پس از جنگ (۱۹۴۶ تا دههٔ ۱۹۶۰)','سینمای مستند و تجربی بعد از جنگ (۱۹۴۵ تا اواسط دههٔ ۱۹۶۰)',620,662,'۱۹۴۵ تا اواسط دههٔ ۱۹۶۰','verified',now()),
('bordwell-thompson-film-history-fa',22,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینمای جهان سوم در دهه‌های ۱۹۶۰ و ۱۹۷۰: تولید انبوه و سیاست انقلابی',663,695,'دهه‌های ۱۹۶۰ و ۱۹۷۰','verified',now()),
('bordwell-thompson-film-history-fa',23,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینمای سیاسی ـ انتقادی دهه‌های ۱۹۶۰–۱۹۷۰',696,730,'دهه‌های ۱۹۶۰ و ۱۹۷۰','verified',now()),
('bordwell-thompson-film-history-fa',24,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینمای مستند و تجربی از اواخر دههٔ ۱۹۶۰ تاکنون',731,758,'از اواخر دههٔ ۱۹۶۰ تاکنون','verified',now()),
('bordwell-thompson-film-history-fa',25,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سقوط و صعود هالیوود از دههٔ ۱۹۶۰ تاکنون',759,787,'از دههٔ ۱۹۶۰ تاکنون','verified',now()),
('bordwell-thompson-film-history-fa',26,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینماهای نو و تحولات نو اروپا، شوروی و کشورهای حوزهٔ اقیانوس آرام از دههٔ ۱۹۷۰ تاکنون',788,831,'از دههٔ ۱۹۷۰ تاکنون','verified',now()),
('bordwell-thompson-film-history-fa',27,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینماهای نو در کشورهای در حال توسعه از دههٔ ۱۹۷۰ تاکنون',832,866,'از دههٔ ۱۹۷۰ تاکنون','verified',now()),
('bordwell-thompson-film-history-fa',28,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','سینمای آمریکا و صنعت سرگرمی: دههٔ ۱۹۸۰ و پس از آن',867,906,'دههٔ ۱۹۸۰ و پس از آن','verified',now()),
('bordwell-thompson-film-history-fa',29,'بخش پنجم: سینمای معاصر از سال ۱۹۶۰ تاکنون','پیش به سوی فرهنگ سینمایی جهانی',907,936,'فرهنگ سینمایی جهانی','verified',now())
on conflict (book_slug, chapter_number) do update
set part_title_fa = excluded.part_title_fa,
    title_fa = excluded.title_fa,
    start_page_printed = excluded.start_page_printed,
    end_page_printed = excluded.end_page_printed,
    historical_period = excluded.historical_period,
    verification_status = excluded.verification_status,
    updated_at = now();

commit;
