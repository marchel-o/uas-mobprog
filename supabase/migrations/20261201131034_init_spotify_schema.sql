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

create type public.playlist_category as enum('recent', 'made_for_you', 'user_created');