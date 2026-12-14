create table public.finance_items (household uuid not null, kind text not null, item_key text not null, value jsonb not null, primary key(household,kind,item_key));
create table public.finance_members (user_id uuid primary key references auth.users(id), household uuid not null);
alter table public.finance_members enable row level security;
alter table public.finance_items enable row level security;
create policy own_membership on public.finance_members for select to authenticated using (user_id=auth.uid());
create policy household_access on public.finance_items for all to authenticated using (household in (select household from public.finance_members where user_id=auth.uid())) with check (household in (select household from public.finance_members where user_id=auth.uid()));
grant select on public.finance_members to authenticated;
grant select,insert,update,delete on public.finance_items to authenticated;
alter publication supabase_realtime add table public.finance_items;
-- After both users register, replace the two emails below and run this separately:
-- insert into public.finance_members(user_id,household)
-- select id, '20270000-0000-4000-8000-000000000001'::uuid from auth.users
-- where email in ('husband@example.com','wife@example.com');
