import 'package:flutter/material.dart';

final List<Map<String, dynamic>> libraryItems = [
  {
    'title': 'Liked Songs',
    'subtitle': 'Playlist • 128 lagu',
    'type': 'playlist',
    'color': Colors.deepPurple,
    'pinned': true,
  },
  {
    'title': 'Tulus',
    'subtitle': 'Artis',
    'type': 'artist',
    'color': Colors.teal,
    'pinned': false,
  },
  {
    'title': 'Reality Club',
    'subtitle': 'Artis',
    'type': 'artist',
    'color': Colors.redAccent,
    'pinned': false,
  },
  {
    'title': 'Indo Pop Hits',
    'subtitle': 'Playlist • 42 lagu',
    'type': 'playlist',
    'color': Colors.blueGrey,
    'pinned': false,
  },
  {
    'title': 'Lost in Translation',
    'subtitle': 'Album • Reality Club',
    'type': 'album',
    'color': Colors.indigo,
    'pinned': false,
  },
  {
    'title': 'Late Night Vibes',
    'subtitle': 'Playlist • 60 lagu',
    'type': 'playlist',
    'color': Colors.green,
    'pinned': false,
  },
];

List<String> get libraryArtistNames => libraryItems
    .where((item) => item['type'] == 'artist')
    .map((item) => item['title'] as String)
    .toList();