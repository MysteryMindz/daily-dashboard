-- Deferred commercial experiment. Do not deploy for personal use.
begin;
create schema if not exists licensing;
revoke all on schema licensing from public,anon,authenticated;
create table licensing.accounts(
 user_id uuid primary key references auth.users on delete cascade,
 status text not null default 'pending' check(status in ('pending','active','suspended','revoked')),
 expires_at timestamptz, activated_at timestamptz, seller_note text
);
insert into licensing.accounts(user_id) select id from auth.users;
create table licensing.slots(
 user_id uuid references licensing.accounts on delete cascade,
 platform text check(platform in ('android','windows')),
 session_id uuid unique not null references auth.sessions(id) on delete cascade,
 primary key(user_id,platform)
);
create function public.activate_session(slot_name text) returns text
language plpgsql security definer set search_path='' as $$
declare
 u uuid:=auth.uid();
 s uuid:=(auth.jwt()->>'session_id')::uuid;
 a licensing.accounts%rowtype;
begin
 if slot_name is null or slot_name not in ('android','windows') or not exists(
 select from auth.sessions where id=s and user_id=u) then return 'denied'; end if;
 if not exists(select from auth.users where id=u and email_confirmed_at is not null) then return 'unverified'; end if;
 insert into licensing.accounts(user_id) values(u) on conflict do nothing;
 select * into a from licensing.accounts where user_id=u for update;
 if a.status <> 'active' then return a.status; end if;
 if a.expires_at<=now() then return 'expired'; end if;
 insert into licensing.slots values(u,slot_name,s) on conflict do nothing;
 if exists(select from licensing.slots where user_id=u and platform=slot_name and session_id=s) then return 'active'; end if;
 return 'occupied';
end $$;
revoke all on function public.activate_session(text) from public,anon;
grant execute on function public.activate_session(text) to authenticated;

create function licensing.allowed() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select from licensing.accounts a join licensing.slots d using(user_id)
 join auth.sessions s on s.id=d.session_id and s.user_id=a.user_id
 where a.user_id=auth.uid() and d.session_id=(auth.jwt()->>'session_id')::uuid
 and a.status='active' and (a.expires_at is null or a.expires_at>now()))
$$;
grant usage on schema licensing to authenticated;
revoke all on all tables in schema licensing from public,anon,authenticated;
revoke all on function licensing.allowed() from public,anon;
grant execute on function licensing.allowed() to authenticated;
do $$
declare t text;
begin
 for t in select distinct tablename from pg_policies where schemaname='public' and policyname in ('owner_select','profile_select') loop
 execute format('create policy paid_session on public.%I as restrictive for all to authenticated using ((select licensing.allowed())) with check ((select licensing.allowed()))',t);
 end loop;
end $$;
commit;
