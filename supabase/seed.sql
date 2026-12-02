insert into songs (id, title, artist, cover_url, duration_second, play_count, genre)
values
  ('11111111-1111-1111-1111-111111111111', 'Nights', 'Frank Ocean', 'https://picsum.photos/seed/nights/300', 650, 120, 'hiphop'),
  ('22222222-2222-2222-2222-222222222222', '505', 'Arctic Monkeys', 'https://picsum.photos/seed/505/300', 632, 98, 'rock'),
  ('33333333-3333-3333-3333-333333333333', 'Les', 'Childish Gambino', 'https://picsum.photos/seed/les/300', 342, 85, 'hiphop'),
  ('44444444-4444-4444-4444-444444444444', '2112', 'Reality Club', 'https://picsum.photos/seed/2112/300', 793, 68, 'indie'),
  ('55555555-5555-5555-5555-555555555555', 'Umbrella', 'Rihanna', 'https://picsum.photos/seed/umbrella/300', 643, 156, 'pop')
on conflict (id) do nothing;

insert into songs (id, title, artist, cover_url, duration_second, play_count, type)
values
  ('66666666-6666-6666-6666-666666666666', 'Ketika Vior Dipuji Dokter', 'Raditya Dika', 'https://picsum.photos/seed/ketika/300', 1063, 200, 'podcast'),
  ('77777777-7777-7777-7777-777777777777', '901 Jaga Malam Penuh Horror!!!', 'Nessie Judge', 'https://picsum.photos/seed/901/300', 2647, 156, 'podcast'),
  ('88888888-8888-8888-8888-888888888888', '"Love, oh, Love" Normanela Talks', 'Normanela Talks', 'https://picsum.photos/seed/love/300', 2521, 156, 'podcast')
on conflict (id) do nothing;



insert into public.playlists (id, user_id, title, description, cover_url, category, type)
values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', null, 'Discover Weekly', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/chill/300', 'recent', 'music'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', null, 'Daily Mix 1', 'Frank Ocean, Arctic Monkeys, and more', 'https://picsum.photos/seed/mix1/300', 'made_for_you', 'music'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', null, 'Ketika Vior Dipuji Dokter', 'Kumpulan episode diskusi apalah', 'https://picsum.photos/seed/podshow/300', 'made_for_you', 'podcast'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', null, 'Daily Mix 2', 'Tulus, Hindia, Nadin Amizah and more', 'https://picsum.photos/seed/mix2/300', 'made_for_you', 'music'),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', null, 'Chill Hits', 'Kick back to the best new and recent chill hits.', 'https://picsum.photos/seed/chill/300', 'made_for_you', 'music'),
  ('ffffffff-ffff-ffff-ffff-ffffffffffff', null, 'Indo Pop Hits', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/indo/300', 'recent', 'music'),
  ('a1111111-1111-1111-1111-111111111111', null, 'Daily Mix 4', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/daily/300', 'recent', 'music'),
  ('a2222222-2222-2222-2222-222222222222', null, 'Daily Mix 3', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/mixed/300', 'recent', 'music'),
  ('a3333333-3333-3333-3333-333333333333', null, 'Late Night Vibes', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/late/300', 'recent', 'music'),
  ('a4444444-4444-4444-4444-444444444444', null, 'Top 50 Global', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/top/300', 'recent', 'music'),
  ('a5555555-5555-5555-5555-555555555555', null, 'Liked Songs', 'Your weekly mixtape of fresh music.', 'https://picsum.photos/seed/liked/300', 'recent', 'music')
on conflict (id) do nothing;

insert into public.playlist_songs (playlist_id, song_id, position)
values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 1),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 1),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '22222222-2222-2222-2222-222222222222', 2),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '66666666-6666-6666-6666-666666666666', 1)
on conflict (playlist_id, song_id) do nothing;
