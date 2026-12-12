-- Run once in a NEW Supabase project, after creating the two confirmed Auth users.
-- Replace the two email addresses below before running.
begin;
create table public.level28_members (user_id uuid primary key references auth.users(id) on delete cascade);
insert into public.level28_members(user_id) select id from auth.users where lower(email) in (lower('wife@example.com'),lower('husband@example.com'));
do $$ begin if (select count(*) from public.level28_members) <> 2 then raise exception 'Create both Auth users and replace the two emails first'; end if; end $$;
create table public.level28_entries (
 id uuid primary key default gen_random_uuid(), kind text not null check(kind in ('ほくろ除去','脱毛','肌治療','その他')),
 amount integer not null check(amount between 1 and 30000), used_on date not null,
 memo text not null default '' check(char_length(memo)<=200), created_at timestamptz not null default now()
);
alter table public.level28_members enable row level security;
alter table public.level28_entries enable row level security;
revoke all on public.level28_members,public.level28_entries from public,anon,authenticated;
grant select on public.level28_members,public.level28_entries to authenticated;
create policy own_membership on public.level28_members for select to authenticated using(user_id=(select auth.uid()));
create policy members_read on public.level28_entries for select to authenticated using(exists(select 1 from public.level28_members where user_id=(select auth.uid())));
create function public.level28_mutate(p_action text,p_id uuid,p_kind text,p_amount integer,p_date date,p_memo text)
returns void language plpgsql security definer set search_path='' as $$
declare old_amount integer := 0; spent bigint;
begin
 if auth.uid() is null or not exists(select 1 from public.level28_members where user_id=auth.uid()) then raise exception 'アクセス権がありません'; end if;
 perform pg_catalog.pg_advisory_xact_lock(280030000);
 if p_action in ('update','delete') then
  select amount into old_amount from public.level28_entries where id=p_id;
  if not found then raise exception '履歴が見つかりません'; end if;
 end if;
 if p_action='delete' then delete from public.level28_entries where id=p_id; return; end if;
 if p_action is null or p_action not in ('insert','update') then raise exception '無効な操作'; end if;
 if p_amount is null or p_amount<1 or p_amount>30000 then raise exception '金額を確認してください'; end if;
 select coalesce(sum(amount),0) into spent from public.level28_entries;
 if spent-old_amount+p_amount>30000 then raise exception '残高を超えています'; end if;
 if p_action='insert' then insert into public.level28_entries(kind,amount,used_on,memo) values(p_kind,p_amount,p_date,coalesce(p_memo,''));
 else update public.level28_entries set kind=p_kind,amount=p_amount,used_on=p_date,memo=coalesce(p_memo,'') where id=p_id; end if;
end $$;
revoke all on function public.level28_mutate(text,uuid,text,integer,date,text) from public,anon,authenticated;
grant execute on function public.level28_mutate(text,uuid,text,integer,date,text) to authenticated;
commit;
