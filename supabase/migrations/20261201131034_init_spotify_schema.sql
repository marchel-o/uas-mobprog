create type public.content_type as enum ('music', 'podcast');
create type public.music_genre as enum (
  'pop',
  'rock',
  'hiphop',
  'rnb',
  'indie',
  'jazz',
  'electronic'
);

create table if not exists songs (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  artist text not null,
  cover_url text,
  audio_url text,
  play_count int default 0,
  type public.content_type not null default 'music',
  genre public.music_genre default null,
  created_at timestamp with time zone default now()
);

alter table songs enable row level security;

create policy "Public read songs" on songs for select using (true);
create policy "Public update songs" on songs for update using (true);
grant select on table public.songs to anon, authenticated;



create table user_saved_songs (
  user_id uuid references auth.users(id) on delete cascade,
  song_id uuid references songs(id) on delete cascade,
  created_at timestamp with time zone default now(),
  primary key (user_id, song_id)
);

alter table user_saved_songs enable row level security;

create policy "Manage own saved songs"
on user_saved_songs
for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);
grant all on table public.user_saved_songs to authenticated;