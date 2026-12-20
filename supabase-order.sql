-- Lets you set the order of testimonials from /admin.html. Run once in Supabase SQL Editor.
alter table public.testimonials add column if not exists position integer;

-- Number the ones already showing, in their current order.
update public.testimonials t set position = s.n
from (select id, row_number() over (order by approved_at nulls last, created_at) as n
      from public.testimonials where status = 'approved') s
where t.id = s.id and t.position is null;

-- Visitors may read (and sort by) the position, never set it.
grant select (position) on public.testimonials to anon;
