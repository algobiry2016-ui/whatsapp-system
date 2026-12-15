-- راشد (الدور helper) يشوف العملاء المحتملين بدون ما يضيف أو يعدّل أو يحذف (طلب رؤوف 2026-12-15).
-- سجل الطلبات يقراه من قبل (wa_orders_sel لأي حساب في النظام)، والتعديل والحذف لمنال والإدارة بس.
-- الشكاوى والنشاط اليومي والتقارير تبقى مقفلة عليه.
drop policy if exists wa_leads_sel on wa_leads;
create policy wa_leads_sel on wa_leads for select to authenticated using (wa_role() in ('staff','admin','helper'));
