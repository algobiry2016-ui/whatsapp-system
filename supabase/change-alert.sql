-- تنبيه الإدارة لما موظف (منال أو راشد) يعدّل أو يحذف طلب أو شكوى (طلب رؤوف 2026-12-15).
-- الإضافة ما لها تنبيه. وتغيير الحالة بس (تم التجهيز، تم التوصيل...) ما له تنبيه، عشان ما يصير إزعاج.
-- تعديلات الإدارة نفسها وبرنامج الطلبات (مفتاح الخدمة) ما لها تنبيه.
-- يوصل للإدارة إشعار جوال، وتيليجرام إذا مضبوط في Secrets الدالة wa-push (?job=change).
create or replace function public.wa_change_notify() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  r text := wa_role();
  o jsonb := to_jsonb(old);
  n jsonb := case when tg_op = 'UPDATE' then to_jsonb(new) else null end;
  ign text[] := array['status','delivered_at','verified','verified_by','verified_at','updated_at','updated_by'];
  changed text[];
begin
  if r is null or r = 'admin' then return null; end if;
  if tg_op = 'UPDATE' then
    select array_agg(k order by k) into changed
      from jsonb_object_keys(n) k
     where not (k = any(ign)) and (n -> k) is distinct from (o -> k);
    if changed is null then return null; end if;   -- تغيير حالة بس
  end if;
  perform net.http_post(
    url     := 'https://eolnpozfksejyfkdcpuz.supabase.co/functions/v1/wa-push?job=change',
    headers := jsonb_build_object('Content-Type','application/json','x-cron-secret',(select v from public.wa_push_config where k='cron_secret')),
    body    := jsonb_build_object(
      'op', lower(tg_op), 'tbl', tg_table_name,
      'who', coalesce((select name from wa_profiles where lower(email) = lower(auth.jwt() ->> 'email')), auth.jwt() ->> 'email'),
      'old', o, 'new', n, 'changed', to_jsonb(coalesce(changed, '{}'::text[]))));
  return null;
end $$;

drop trigger if exists wa_orders_change_notify on public.wa_orders;
create trigger wa_orders_change_notify after update or delete on public.wa_orders
  for each row execute function public.wa_change_notify();
drop trigger if exists wa_complaints_change_notify on public.wa_complaints;
create trigger wa_complaints_change_notify after update or delete on public.wa_complaints
  for each row execute function public.wa_change_notify();

-- إيقاف التنبيه:
-- drop trigger if exists wa_orders_change_notify on public.wa_orders;
-- drop trigger if exists wa_complaints_change_notify on public.wa_complaints;
