insert into songs (id, title, artist, cover_url, play_count, is_saved)
values
  ('11111111-1111-1111-1111-111111111111', 'Nights', 'Frank Ocean', 'https://picsum.photos/seed/nights/300', 120, true),
  ('22222222-2222-2222-2222-222222222222', '505', 'Arctic Monkeys', 'https://picsum.photos/seed/505/300', 98, false),
  ('33333333-3333-3333-3333-333333333333', 'Les', 'Childish Gambino', 'https://picsum.photos/seed/les/300', 85, false)
on conflict (id) do nothing;