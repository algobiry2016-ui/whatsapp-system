-- راشد (الدور helper) بنفس صلاحيات منال، إلا التقارير (طلب رؤوف 2026-12-15).
-- التقارير مخفية في الصفحة بس، لأنها تنحسب في المتصفح من نفس الجداول.
-- يبقى للإدارة بس: التحقق من وصول التحويل، والاعتماد، وسجل التدقيق، وحذف الملفات.
-- يلغي القيود اللي في helper-role.sql و helper-view.sql.
do $$
declare t text; c text;
begin
  foreach t in array array['wa_orders','wa_complaints','wa_leads','wa_daily'] loop
    foreach c in array array['sel','ins','upd','del'] loop
      if t = 'wa_orders' and c in ('sel','ins') then continue; end if;   -- مفتوحة لأي حساب في النظام من قبل
      execute format('drop policy if exists %I on %I', t||'_'||c, t);
      execute format('create policy %I on %I for %s to authenticated %s',
        t||'_'||c, t,
        case c when 'sel' then 'select' when 'ins' then 'insert' when 'upd' then 'update' else 'delete' end,
        case c when 'ins' then 'with check (wa_role() in (''staff'',''helper'',''admin''))'
               else 'using (wa_role() in (''staff'',''helper'',''admin''))' end);
    end loop;
  end loop;
end $$;
