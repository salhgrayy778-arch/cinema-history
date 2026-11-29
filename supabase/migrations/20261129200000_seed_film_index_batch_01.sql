-- Film-index extraction batch 01.
-- Source: the printed index, page 987 (PDF scan page 1033).
-- Titles and page references were transcribed from the Persian scan.
-- Years are populated only when explicitly printed in the index; other years are not guessed.

begin;

with src(title_original,title_fa,release_year,source_status,research_note,page_refs) as (
  values
('Skeleton Dance','اسکلت‌ها',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[305]::integer[]),
('Danse macabre','رقص خوفناک',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[233]::integer[]),
('Rainbow Dance','رقص رنگین‌کمان',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[415]::integer[]),
('Dirty Dancing','رقص کثیف',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[890]::integer[]),
('Les Valseuses','رقصندگان والس',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[796]::integer[]),
('The Congress Dances','رقص‌های کنگره',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[262]::integer[]),
('Roma','روما',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[560]::integer[]),
('Roma ore 11','روما ساعت ۱۱',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[468]::integer[]),
('Renaldo and Clara','رنالدو و کلارا',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[732]::integer[]),
('The Color Purple','رنگ ارغوانی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[779]::integer[]),
('The Color of Pomegranates','رنگ انار',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[701,815,816]::integer[]),
('The Color of Money','رنگ پول',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[783]::integer[]),
('The Rainbow (Raduga)','رنگین‌کمان',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[349]::integer[]),
('Les Liaisons dangereuses','روابط خطرناک',1960,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[616]::integer[]),
('Psyche','روان',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[641]::integer[]),
('Psycho','روانی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[437,451,780]::integer[]),
('Fox and His Friends','روباه و دوستانش',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[625,737]::integer[]),
('The Little Foxes','روباه‌های کوچک',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[293,489]::integer[]),
('Ghost','روح',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[766]::integer[]),
('The Ghost Goes West','روح به غرب می‌رود',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[371]::integer[]),
('Spirit of the Beehive (El espíritu de la colmena)','روح کندوی زنبور عسل',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[803]::integer[]),
('Spring River Flows East (Yijiang chunshui xiang dong liu)','رود بهاری به شرق جاری است',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[532]::integer[]),
('The River','رودخانه',1937,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[399,400]::integer[]),
('The River','رودخانه',1951,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[494,495,527]::integer[]),
('Rio Escondido','رودخانه پنهان',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[544]::integer[]),
('Dreaming Rivers','رودخانه‌های رؤیابین',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[725]::integer[]),
('Red River','رود سرخ',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[443,444]::integer[]),
('Independence Day','روز استقلال',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[873,876,890,910]::integer[]),
('Rosa Luxemburg','رزا لوکزامبورگ',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[799]::integer[]),
('Day for Night (La Nuit américaine)','روز برای شب (شب آمریکایی)',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[585,801]::integer[]),
('Bonjour Tristesse','روز به‌خیر تریستس',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[583]::integer[]),
('Jour de fête','روز تعطیل',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[499]::integer[]),
('A Dream Walking','رفتن در رؤیا',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[306]::integer[]),
('Il Bandito','راهزن',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[468]::integer[]),
('Red Light Bandit (O Bandido da Luz Vermelha)','راهزن چراغ قرمز',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[671]::integer[]),
('Way Down East','راه شرق',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[213]::integer[]),
('The Milky Way (La Voie lactée)','راه شیری',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[552]::integer[]),
('My Way Home','راه من به خانه',1965,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[606]::integer[]),
('My Way Home','راه من به خانه',1977,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[797]::integer[]),
('Another Way (Egyma''sa Ne''zve)','راهی دیگر',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[811]::integer[]),
('Yol (The Way)','یول',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[857]::integer[]),
('Rebecca','ربکا',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[280,295]::integer[]),
('Seven Footprints to Satan','هفت رد پای شیطان',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[209]::integer[]),
('Rose Hobart','رز هوبارت',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[714]::integer[]),
('Parade','رژه',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[569]::integer[]),
('The Big Parade','رژه بزرگ',1925,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[205]::integer[]),
('The Big Parade (Da Yuebing)','رژه بزرگ',1984,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[852]::integer[]),
('The Love Parade','رژه عشق',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[259,291]::integer[]),
('Alice''s Restaurant','رستوران آلیس',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[761]::integer[]),
('Nude Restaurant','رستوران برهنه',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[654]::integer[]),
('Common Threads: Stories from the Quilt','رشته‌های مشترک: داستان‌های لحافی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[736]::integer[]),
('Kameradschaft','رفاقت',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[451]::integer[]),
('Welfare','رفاه اجتماعی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[733]::integer[]),
('Jolly Fellows (Vesyolye rebyata)','رفقای شاد و شنگول',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[346]::integer[]),
('Dancer in the Dark','رقاص در تاریکی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[917,918]::integer[]),
('The Dancing Girl of Izu (Izu no odoriko)','رقاصهٔ ایزو',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[321]::integer[]),
('The Wall (Duvar)','دیوار',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[857]::integer[]),
('American Graffiti','دیوارنوشتهٔ آمریکایی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[774,775]::integer[]),
('Beauty and the Beast','دیو و دلبر',1945,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[496]::integer[]),
('Beauty and the Beast','دیو و دلبر',1991,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[777,890]::integer[]),
('David Copperfield','دیوید کاپرفیلد',1935,'verified','سال ساخت در مدخل نمایهٔ چاپی ۹۸۷ درج شده است.',array[293]::integer[]),
('Red Sorghum (Hong Gaoliang)','ذرت سرخ',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[852]::integer[]),
('Speck in the Water (Nunal sa tubig)','ذره‌ای در آب',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[843]::integer[]),
('Zen for Film','ذن برای فیلم',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[652]::integer[]),
('Ruby in Paradise','یاقوت در بهشت',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[899]::integer[]),
('Robin Hood','رابین هود',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[777]::integer[]),
('Hungarian Rhapsody (Magyar Rapszodia)','راپسودی مجار',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[811]::integer[]),
('Raja Harischandra','راجا هاریشچاندرا',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[75]::integer[]),
('Roger & Me','راجر و من',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[734,934]::integer[]),
('The Secret of NIMH','راز نیم',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[777,890]::integer[]),
('The Secret (Feng Jie)','راز',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[846]::integer[]),
('Raskolnikow','راسکولنیکوف',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[142]::integer[]),
('Rushmore','راشمور',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[900]::integer[]),
('Rashomon','راشومون',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[516,520,521,557]::integer[]),
('Rocky','راکی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[761]::integer[]),
('Rambo','رمبو',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[764,870,890]::integer[]),
('Ran','ران',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[557]::integer[]),
('Rancho Notorious','رانچوی بدنام',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[449]::integer[]),
('Taxi Driver','راننده تاکسی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[759,782,783,784,866]::integer[]),
('The Way of the Dragon','راه اژدها',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[666]::integer[]),
('The Great Road (Veliky put)','راه بزرگ',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[243]::integer[]),
('Space Jam','ربندان فضایی',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[879]::integer[]),
('March of the Garter Snakes','راهپیمایی مارهای گارتر',null,'needs_review','عنوان و شماره‌صفحه از نمایهٔ چاپی ۹۸۷ استخراج شده؛ سال ساخت در این مدخل درج نشده و نیازمند راستی‌آزمایی است.',array[652]::integer[])
)
insert into public.films(title_original,title_fa,release_year,source_status,research_note)
select s.title_original,s.title_fa,s.release_year,s.source_status,s.research_note
from src s
where not exists (
  select 1 from public.films f
  where f.title_original=s.title_original
    and f.release_year is not distinct from s.release_year
    and f.director is null
);

with src(title_original,release_year,page_refs) as (
  values
('Skeleton Dance',null,array[305]::integer[]),
('Danse macabre',null,array[233]::integer[]),
('Rainbow Dance',null,array[415]::integer[]),
('Dirty Dancing',null,array[890]::integer[]),
('Les Valseuses',null,array[796]::integer[]),
('The Congress Dances',null,array[262]::integer[]),
('Roma',null,array[560]::integer[]),
('Roma ore 11',null,array[468]::integer[]),
('Renaldo and Clara',null,array[732]::integer[]),
('The Color Purple',null,array[779]::integer[]),
('The Color of Pomegranates',null,array[701,815,816]::integer[]),
('The Color of Money',null,array[783]::integer[]),
('The Rainbow (Raduga)',null,array[349]::integer[]),
('Les Liaisons dangereuses',1960,array[616]::integer[]),
('Psyche',null,array[641]::integer[]),
('Psycho',null,array[437,451,780]::integer[]),
('Fox and His Friends',null,array[625,737]::integer[]),
('The Little Foxes',null,array[293,489]::integer[]),
('Ghost',null,array[766]::integer[]),
('The Ghost Goes West',null,array[371]::integer[]),
('Spirit of the Beehive (El espíritu de la colmena)',null,array[803]::integer[]),
('Spring River Flows East (Yijiang chunshui xiang dong liu)',null,array[532]::integer[]),
('The River',1937,array[399,400]::integer[]),
('The River',1951,array[494,495,527]::integer[]),
('Rio Escondido',null,array[544]::integer[]),
('Dreaming Rivers',null,array[725]::integer[]),
('Red River',null,array[443,444]::integer[]),
('Independence Day',null,array[873,876,890,910]::integer[]),
('Rosa Luxemburg',null,array[799]::integer[]),
('Day for Night (La Nuit américaine)',null,array[585,801]::integer[]),
('Bonjour Tristesse',null,array[583]::integer[]),
('Jour de fête',null,array[499]::integer[]),
('A Dream Walking',null,array[306]::integer[]),
('Il Bandito',null,array[468]::integer[]),
('Red Light Bandit (O Bandido da Luz Vermelha)',null,array[671]::integer[]),
('Way Down East',null,array[213]::integer[]),
('The Milky Way (La Voie lactée)',null,array[552]::integer[]),
('My Way Home',1965,array[606]::integer[]),
('My Way Home',1977,array[797]::integer[]),
('Another Way (Egyma''sa Ne''zve)',null,array[811]::integer[]),
('Yol (The Way)',null,array[857]::integer[]),
('Rebecca',null,array[280,295]::integer[]),
('Seven Footprints to Satan',null,array[209]::integer[]),
('Rose Hobart',null,array[714]::integer[]),
('Parade',null,array[569]::integer[]),
('The Big Parade',1925,array[205]::integer[]),
('The Big Parade (Da Yuebing)',1984,array[852]::integer[]),
('The Love Parade',null,array[259,291]::integer[]),
('Alice''s Restaurant',null,array[761]::integer[]),
('Nude Restaurant',null,array[654]::integer[]),
('Common Threads: Stories from the Quilt',null,array[736]::integer[]),
('Kameradschaft',null,array[451]::integer[]),
('Welfare',null,array[733]::integer[]),
('Jolly Fellows (Vesyolye rebyata)',null,array[346]::integer[]),
('Dancer in the Dark',null,array[917,918]::integer[]),
('The Dancing Girl of Izu (Izu no odoriko)',null,array[321]::integer[]),
('The Wall (Duvar)',null,array[857]::integer[]),
('American Graffiti',null,array[774,775]::integer[]),
('Beauty and the Beast',1945,array[496]::integer[]),
('Beauty and the Beast',1991,array[777,890]::integer[]),
('David Copperfield',1935,array[293]::integer[]),
('Red Sorghum (Hong Gaoliang)',null,array[852]::integer[]),
('Speck in the Water (Nunal sa tubig)',null,array[843]::integer[]),
('Zen for Film',null,array[652]::integer[]),
('Ruby in Paradise',null,array[899]::integer[]),
('Robin Hood',null,array[777]::integer[]),
('Hungarian Rhapsody (Magyar Rapszodia)',null,array[811]::integer[]),
('Raja Harischandra',null,array[75]::integer[]),
('Roger & Me',null,array[734,934]::integer[]),
('The Secret of NIMH',null,array[777,890]::integer[]),
('The Secret (Feng Jie)',null,array[846]::integer[]),
('Raskolnikow',null,array[142]::integer[]),
('Rushmore',null,array[900]::integer[]),
('Rashomon',null,array[516,520,521,557]::integer[]),
('Rocky',null,array[761]::integer[]),
('Rambo',null,array[764,870,890]::integer[]),
('Ran',null,array[557]::integer[]),
('Rancho Notorious',null,array[449]::integer[]),
('Taxi Driver',null,array[759,782,783,784,866]::integer[]),
('The Way of the Dragon',null,array[666]::integer[]),
('The Great Road (Veliky put)',null,array[243]::integer[]),
('Space Jam',null,array[879]::integer[]),
('March of the Garter Snakes',null,array[652]::integer[])
),
refs as (
  select s.title_original,s.release_year,unnest(s.page_refs) as page_number
  from src s
)
insert into public.film_mentions(film_id,chapter_id,page_number,mention_type,context_summary)
select f.id,c.id,r.page_number,'index_reference','ارجاع در نمایهٔ پایانی کتاب؛ صفحهٔ چاپی نمایه: ۹۸۷.'
from refs r
join public.films f
  on f.title_original=r.title_original
 and f.release_year is not distinct from r.release_year
 and f.director is null
left join public.chapters c
  on c.book_slug='bordwell-thompson-film-history-fa'
 and r.page_number between c.start_page_printed and c.end_page_printed
where not exists (
  select 1 from public.film_mentions m
  where m.film_id=f.id and m.page_number=r.page_number and m.mention_type='index_reference'
);

commit;
