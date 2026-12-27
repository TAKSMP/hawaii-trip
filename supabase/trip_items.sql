-- ハワイ旅アプリの共有データ（ちょうむしポイントと同じ家族アカウントで分離）
-- 既存の表・データには触れません。
create table public.trip_items (
  family_id   uuid not null references public.families(id) on delete cascade,
  trip        text not null check (char_length(trip) between 1 and 40),
  id          text not null check (char_length(id) between 1 and 80),
  data        jsonb not null check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 100000),
  updated_at  timestamptz not null default now(),
  primary key (family_id, trip, id)
);
create trigger trip_items_touch before update on public.trip_items
  for each row execute function public.touch_updated_at();

alter table public.trip_items enable row level security;
create policy trip_items_select on public.trip_items for select to authenticated
  using (public.is_family_member(family_id));
create policy trip_items_insert on public.trip_items for insert to authenticated
  with check (public.is_family_member(family_id));
create policy trip_items_update on public.trip_items for update to authenticated
  using (public.is_family_member(family_id)) with check (public.is_family_member(family_id));
create policy trip_items_delete on public.trip_items for delete to authenticated
  using (public.is_family_member(family_id));

revoke all on public.trip_items from anon, public, authenticated;
grant select, delete, insert (family_id, trip, id, data), update (family_id, trip, id, data)
  on public.trip_items to authenticated;
