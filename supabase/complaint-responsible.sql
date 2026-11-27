-- المتسبب في الشكوى: إضافة "المنسق" للقيم المسموحة (طلب رؤوف 2026-11-27).
-- الواجهة كانت تقترح "المنسق" والقيد ما يقبله، فانرفضت شكوى منال:
-- new row for relation "wa_complaints" violates check constraint "wa_complaints_responsible_check"
-- انطبق على القاعدة 2026-11-27. والقائمة لازم تطابق RESP في index.html.
alter table public.wa_complaints drop constraint if exists wa_complaints_responsible_check;
alter table public.wa_complaints add constraint wa_complaints_responsible_check
  check (responsible = any (array['المندوب','التجهيز','خدمة العملاء','المورد','العميل','غير محدد','المنسق']::text[]));
