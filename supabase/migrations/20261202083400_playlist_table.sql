create table if not exists public.playlists (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  description text,
  cover_url text,
  category public.playlist_category not null default 'user_created',
  type public.content_type not null default 'music',
  created_at timestamp with time zone default now()
);

create table if not exists public.playlist_songs (
  playlist_id uuid not null references public.playlists(id) on delete cascade,
  song_id uuid not null references public.songs(id) on delete cascade,
  position int not null default 0,
  added_at timestamp with time zone default now(),
  primary key (playlist_id, song_id)
);

alter table public.playlists enable row level security;
alter table public.playlist_songs enable row level security;
grant select, insert, update, delete on table public.playlists to anon, authenticated;
grant select, insert, update, delete on table public.playlist_songs to anon, authenticated;

create policy "Read system or own playlists"
  on public.playlists for select
  using (user_id is null or auth.uid() = user_id);

create policy "Insert own playlists"
  on public.playlists for insert
  with check (auth.uid() = user_id);

create policy "Update own playlists"
  on public.playlists for update
  using (auth.uid() = user_id);

create policy "Delete own playlists"
  on public.playlists for delete
  using (auth.uid() = user_id);

create policy "Read system or own playlist songs"
  on public.playlist_songs for select
  using (
    exists (
      select 1 from public.playlists
      where playlists.id = playlist_songs.playlist_id
        and (playlists.user_id is null or playlists.user_id = auth.uid())
    )
  );

create policy "Manage songs in own playlists"
  on public.playlist_songs for all
  using (
    exists (
      select 1 from public.playlists
      where playlists.id = playlist_songs.playlist_id
        and playlists.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.playlists
      where playlists.id = playlist_songs.playlist_id
        and playlists.user_id = auth.uid()
    )
  );