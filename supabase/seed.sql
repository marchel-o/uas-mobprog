insert into songs (id, title, artist, cover_url, play_count, genre)
values
  ('11111111-1111-1111-1111-111111111111', 'Nights', 'Frank Ocean', 'https://picsum.photos/seed/nights/300', 120, 'hiphop'),
  ('22222222-2222-2222-2222-222222222222', '505', 'Arctic Monkeys', 'https://picsum.photos/seed/505/300', 98, 'rock'),
  ('33333333-3333-3333-3333-333333333333', 'Les', 'Childish Gambino', 'https://picsum.photos/seed/les/300', 85, 'hiphop'),
  ('44444444-4444-4444-4444-444444444444', '2112', 'Reality Club', 'https://picsum.photos/seed/2112/300', 68, 'indie'),
  ('55555555-5555-5555-5555-555555555555', 'Umbrella', 'Rihanna', 'https://picsum.photos/seed/umbrella/300', 156, 'pop')
on conflict (id) do nothing;