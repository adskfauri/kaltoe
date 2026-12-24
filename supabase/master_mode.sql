-- 마스터 모드 권한 테이블. Supabase SQL Editor에서 실행한다.
-- 이메일, 비밀번호, service_role 키는 이 파일에 적지 않는다.
begin;
create table public.kaltoe_master (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.kaltoe_master enable row level security;
revoke all on public.kaltoe_master from public, anon, authenticated;
grant select on public.kaltoe_master to authenticated;
create policy kaltoe_master_self on public.kaltoe_master
  for select to authenticated using ((select auth.uid()) = user_id);
commit;

-- 본인 계정 등록: Authentication > Users에서 계정을 만든 뒤 그 UID를 넣어 실행한다.
-- insert into public.kaltoe_master (user_id) values ('<본인 UID>');

-- 점검 1: RLS가 꺼졌거나 정책이 없는 public 테이블
-- select c.relname, c.relrowsecurity as rls, count(p.polname) as policies
--   from pg_class c left join pg_policy p on p.polrelid = c.oid
--  where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
--  group by 1, 2 having not c.relrowsecurity or count(p.polname) = 0;

-- 점검 2: 순위 함수의 권한 방식과 search_path
-- select proname, prosecdef, proconfig from pg_proc where proname = 'kaltoe_rank';

-- 롤백
-- drop table public.kaltoe_master;
