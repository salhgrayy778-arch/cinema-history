-- Correct the edition metadata and full printed pagination from the uploaded Persian PDF.
-- The PDF is the second English edition (2003), translated into Persian by Robert Safarian.
-- Printed pagination is 1-1004; the scanned PDF file contains 1053 image pages.
-- Back matter: conclusion 937-946, bibliography 947-966, glossary 967-986, index 987-1004.

begin;

update public.books
set printed_page_count = 1004,
    pdf_page_count = 1053,
    translator = 'روبرت صافاریان',
    edition_label = 'ترجمهٔ فارسی؛ متن مبدأ: ویرایش دوم انگلیسی (۲۰۰۳)',
    source_file_name = 'Tarikh_Cinema(1).pdf'
where slug = 'bordwell-thompson-film-history-fa';

update public.chapters
set title_fa = 'اختراع و سالیان آغازین سینما (دههٔ ۱۸۸۰–۱۹۰۴)',
    historical_period = 'دههٔ ۱۸۸۰–۱۹۰۴',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number = 1;

update public.chapters
set title_fa = 'هالیوود در واپسین سال‌های سینمای صامت (۱۹۲۰–۱۹۲۸)',
    historical_period = '۱۹۲۰–۱۹۲۸',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number = 7;

update public.chapters
set title_fa = 'موج‌های نو و سینماهای جوان (۱۹۵۸–۱۹۶۷)',
    historical_period = '۱۹۵۸–۱۹۶۷',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number = 20;

update public.chapters
set title_fa = 'سقوط و صعود هالیوود (۱۹۶۰–۱۹۸۰)',
    historical_period = '۱۹۶۰–۱۹۸۰',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number = 25;

update public.chapters
set part_title_fa = 'بخش چهارم: سینمای بعد از جنگ (۱۹۴۵ تا دههٔ ۱۹۶۰)',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number between 15 and 21;

update public.chapters
set part_title_fa = 'بخش پنجم: سینمای معاصر از دههٔ ۱۹۶۰ تاکنون',
    updated_at = now()
where book_slug = 'bordwell-thompson-film-history-fa' and chapter_number between 22 and 29;

commit;
