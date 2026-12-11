-- 쇼핑 리스트 앱의 항목 표 (8.4.3.1)
-- 지금은 로그인 없이 누구나 쓰는 목록: RLS는 켜되 anon과 authenticated 모두 허용(8.5절에서 좁힘)
-- 8.5.3절에서 user_id 열과 「자기 항목만」 정책으로 바꿈: migrations/20261211023237_shop_items_owner_only.sql

create table public.shop_items (
  id uuid primary key default gen_random_uuid(),
  text text not null check (char_length(btrim(text)) between 1 and 200),
  done boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.shop_items enable row level security;

create policy "shop_items 누구나 읽기" on public.shop_items
  for select to anon, authenticated using (true);
create policy "shop_items 누구나 추가" on public.shop_items
  for insert to anon, authenticated with check (true);
create policy "shop_items 누구나 수정" on public.shop_items
  for update to anon, authenticated using (true) with check (true);
create policy "shop_items 누구나 삭제" on public.shop_items
  for delete to anon, authenticated using (true);

-- 공개 키(anon)와 로그인 사용자(authenticated)가 표에 접근할 권한
grant select, insert, update, delete on public.shop_items to anon, authenticated;

-- 실시간 동기화(postgres_changes) 대상에 표를 넣음
alter publication supabase_realtime add table public.shop_items;
