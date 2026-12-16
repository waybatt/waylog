create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 username text unique, display_name text, avatar_url text, bio text,
 created_at timestamptz not null default now()
);
create table if not exists public.diary_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 album_id text not null, album_title text not null, artist text not null,
 cover_url text, rating numeric(2,1) check (rating >= 0 and rating <= 5),
 review text, listened_at date not null default current_date,
 created_at timestamptz not null default now()
);
create table if not exists public.likes (
 user_id uuid not null references auth.users(id) on delete cascade,
 entry_id uuid not null references public.diary_entries(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(user_id, entry_id)
);
alter table public.profiles enable row level security;
alter table public.diary_entries enable row level security;
alter table public.likes enable row level security;
create policy "Profiles are public" on public.profiles for select using (true);
create policy "Own profile insert" on public.profiles for insert with check (auth.uid() = id);
create policy "Own profile update" on public.profiles for update using (auth.uid() = id);
create policy "Diary is public" on public.diary_entries for select using (true);
create policy "Own diary insert" on public.diary_entries for insert with check (auth.uid() = user_id);
create policy "Own diary update" on public.diary_entries for update using (auth.uid() = user_id);
create policy "Own diary delete" on public.diary_entries for delete using (auth.uid() = user_id);
create policy "Likes are public" on public.likes for select using (true);
create policy "Own likes insert" on public.likes for insert with check (auth.uid() = user_id);
create policy "Own likes delete" on public.likes for delete using (auth.uid() = user_id);
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
 insert into public.profiles(id, username, display_name)
 values(new.id, coalesce(new.raw_user_meta_data->>'username', split_part(new.email,'@',1)),
 coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email,'@',1)))
 on conflict(id) do nothing;
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();