-- WORKLINK Ibiza pilot: additive migration; apply only after base schema exists.
begin;
alter table public.posts add column if not exists media text;
alter table public.posts add column if not exists location text not null default '';
alter table public.posts add column if not exists expires_at timestamptz;
create table if not exists public.likes(post_id uuid references public.posts on delete cascade,user_id uuid references public.profiles on delete cascade,primary key(post_id,user_id));
create table if not exists public.bookmarks(post_id uuid references public.posts on delete cascade,user_id uuid references public.profiles on delete cascade,primary key(post_id,user_id));
create table if not exists public.follows(follower uuid references public.profiles on delete cascade,following uuid references public.profiles on delete cascade,primary key(follower,following),check(follower<>following));
create table if not exists public.comments(id uuid primary key default gen_random_uuid(),post_id uuid not null references public.posts on delete cascade,user_id uuid not null references public.profiles on delete cascade,body text not null check(length(body) between 1 and 6000),created_at timestamptz default now());
alter table public.likes enable row level security;
alter table public.bookmarks enable row level security;
alter table public.follows enable row level security;
alter table public.comments enable row level security;
do $$ declare t text; u text; begin
foreach t in array array['likes','bookmarks','follows','comments'] loop
u:=case when t='follows' then 'follower' else 'user_id' end;
execute format('drop policy if exists wl_read on public.%I',t);
execute format('create policy wl_read on public.%I for select to authenticated using (%s)',t,case when t='bookmarks' then 'user_id=auth.uid()' else 'true' end);
execute format('drop policy if exists wl_insert on public.%I',t);
execute format('create policy wl_insert on public.%I for insert to authenticated with check (%I=auth.uid())',t,u);
execute format('drop policy if exists wl_delete on public.%I',t);
execute format('create policy wl_delete on public.%I for delete to authenticated using (%I=auth.uid())',t,u);
end loop; end $$;
create index if not exists wl_posts_sector_kind on public.posts(sector,kind,created_at desc);
commit;
