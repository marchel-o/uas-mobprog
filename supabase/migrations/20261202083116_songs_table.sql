create table if not exists songs (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  artist text not null,
  cover_url text,
  audio_url text,
  play_count int default 0,
  duration_second int not null default 0,
  type public.content_type not null default 'music',
  genre public.music_genre default null,
  created_at timestamp with time zone default now()
);

alter table songs enable row level security;

create policy "Public read songs" on songs for select using (true);
create policy "Public update songs" on songs for update using (true);
grant select on table public.songs to anon, authenticated;