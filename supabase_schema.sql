-- =========================================================
-- Influencer Tracker v2: schema, RLS, storage, realtime
-- Run top to bottom in the Supabase SQL Editor
-- =========================================================

-- ---------- Clean start (development only) ----------
drop table if exists public.outreach_logs cascade;
drop table if exists public.influencers  cascade;
drop table if exists public.campaigns    cascade;
drop table if exists public.profiles     cascade;
drop function if exists public.is_manager();

-- ---------- Tables ----------
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'scout' check (role in ('scout','manager')),
  created_at timestamptz not null default now()
);

create table public.campaigns (
  id bigint generated always as identity primary key,
  name text not null,
  budget bigint not null default 0,
  status text not null default 'active' check (status in ('active','completed')),
  created_by uuid references public.profiles(id) default auth.uid(),
  created_at timestamptz not null default now()
);

create table public.influencers (
  id bigint generated always as identity primary key,
  name text not null,
  platform text not null
    check (platform in ('Instagram','YouTube','LinkedIn','Facebook')),
  followers bigint not null default 0,
  status text not null default 'discovered'
    check (status in ('discovered','contacted','negotiating','approved','rejected')),
  campaign_id bigint references public.campaigns(id) on delete set null,
  assigned_to uuid references public.profiles(id),
  created_by uuid references public.profiles(id) default auth.uid(),
  media_kit_url text,
  notes text,
  created_at timestamptz not null default now()
);

create table public.outreach_logs (
  id bigint generated always as identity primary key,
  influencer_id bigint not null references public.influencers(id) on delete cascade,
  author_id uuid not null references public.profiles(id) default auth.uid(),
  message text not null,
  created_at timestamptz not null default now()
);

-- ---------- Row Level Security on ----------
alter table public.profiles      enable row level security;
alter table public.campaigns     enable row level security;
alter table public.influencers   enable row level security;
alter table public.outreach_logs enable row level security;

-- ---------- Helper ----------
create or replace function public.is_manager()
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'manager'
  );
$$;

-- ---------- Policies: profiles ----------
create policy "profiles read all" on public.profiles
  for select to authenticated using (true);
create policy "profiles insert own" on public.profiles
  for insert to authenticated with check (auth.uid() = id);
create policy "profiles update own" on public.profiles
  for update to authenticated
  using (auth.uid() = id) with check (auth.uid() = id);

-- ---------- Policies: campaigns ----------
create policy "campaigns read all" on public.campaigns
  for select to authenticated using (true);
create policy "campaigns manager insert" on public.campaigns
  for insert to authenticated with check (public.is_manager());
create policy "campaigns manager update" on public.campaigns
  for update to authenticated
  using (public.is_manager()) with check (public.is_manager());
create policy "campaigns manager delete" on public.campaigns
  for delete to authenticated using (public.is_manager());

-- ---------- Policies: influencers ----------
create policy "influencers read all" on public.influencers
  for select to authenticated using (true);
create policy "influencers insert" on public.influencers
  for insert to authenticated
  with check (
    created_by = auth.uid()
    and (status <> 'approved' or public.is_manager())
  );
create policy "influencers update" on public.influencers
  for update to authenticated
  using (
    created_by = auth.uid()
    or assigned_to = auth.uid()
    or public.is_manager()
  )
  with check (
    (created_by = auth.uid() or assigned_to = auth.uid() or public.is_manager())
    and (status <> 'approved' or public.is_manager())
  );
create policy "influencers manager delete" on public.influencers
  for delete to authenticated using (public.is_manager());

-- ---------- Policies: outreach_logs ----------
create policy "logs read all" on public.outreach_logs
  for select to authenticated using (true);
create policy "logs insert own" on public.outreach_logs
  for insert to authenticated with check (author_id = auth.uid());
create policy "logs delete own" on public.outreach_logs
  for delete to authenticated using (author_id = auth.uid());

-- ---------- Storage: private bucket media_kits ----------
insert into storage.buckets (id, name, public)
values ('media_kits', 'media_kits', false)
on conflict (id) do nothing;

drop policy if exists "media_kits upload" on storage.objects;
drop policy if exists "media_kits view"   on storage.objects;

create policy "media_kits upload" on storage.objects
  for insert to authenticated with check (bucket_id = 'media_kits');
create policy "media_kits view" on storage.objects
  for select to authenticated using (bucket_id = 'media_kits');

-- ---------- Realtime ----------
alter publication supabase_realtime add table public.influencers;
alter publication supabase_realtime add table public.outreach_logs;