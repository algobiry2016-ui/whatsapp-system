-- المتسبب في الشكوى نص حر يُكتب بالاسم (قرار رؤوف 2026-11-27).
-- كان عليه قيد يقبل أدوار محددة بس، فانرفضت شكوى منال:
-- new row for relation "wa_complaints" violates check constraint "wa_complaints_responsible_check"
-- انطبق على القاعدة 2026-11-27.
alter table public.wa_complaints drop constraint if exists wa_complaints_responsible_check;
