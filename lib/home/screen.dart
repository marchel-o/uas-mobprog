import 'package:flutter/material.dart';
import 'package:flutter_application_3/home/card_list.dart';
import 'package:flutter_application_3/home/song_list.dart';
import 'package:flutter_application_3/home/tile_list.dart';
import 'package:flutter_application_3/home/topbar.dart';

class HomeScreen extends StatelessWidget{
  const HomeScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    final recentPlaylists = [
      {'title': 'Liked Songs', 'color': Colors.deepPurple},
      {'title': 'Daily Mix 1', 'color': Colors.teal},
      {'title': 'Indo Pop Hits', 'color': Colors.redAccent},
      {'title': 'Top 50 Indonesia', 'color': Colors.blueGrey},
      {'title': 'Late Night Vibes', 'color': Colors.indigo},
      {'title': 'Top 50 Global', 'color': Colors.green},
    ];

    final madeForYou = [
      {'title': 'Discover Weekly', 'subtitle': 'Your weekly mixtape of fresh music.'},
      {'title': 'Release Radar', 'subtitle': 'Catch all the latest music from artists you follow.'},
      {'title': 'Daily Mix 2', 'subtitle': 'Tulus, Hindia, Nadin Amizah and more'},
      {'title': 'Chill Hits', 'subtitle': 'Kick back to the best new and recent chill hits.'},
    ];

    final categories = [
      {'title': 'Semua'},
      {'title': 'Musik'},
      {'title': 'Podcast'},
    ];

    final mostReplayed = [
      {'title': 'A Sorrowful Reunion', 'artist': 'Reality Club', 'saved': false},
      {'title': 'Anything You Want', 'artist': 'Reality Club', 'saved': true},
      {'title': '3008', 'artist': 'Childish Gambino', 'saved': true},
    ];

    final podcasts = [
      {'title': 'Ketika Vior Dipuji Dokter', 'subtitle': 'Nov 28, 59 min'},
      {'title': '901 Jaga Malam Penuh Horror!!!', 'subtitle': 'Nov 28, 73 min'},
      {'title': '"Love, oh, Love" Normanela Talks', 'subtitle': 'Nov 27, 84 min'},
      {'title': 'MARKIMPUL BERSAMA BIBI UPIE', 'subtitle': 'Nov 25, 35 min'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        HomeTopBar(categories: categories),

        const SizedBox(height: 16),

        TileList(playlist: recentPlaylists),

        const SizedBox(height: 28),

        const Text(
          'Made For You',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 14),

        CardList(playlist: madeForYou),

        const SizedBox(height: 28),

        const Text(
          'Sering Diputar',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 14),

        SongList(playlist: mostReplayed),

        const SizedBox(height: 28),

        const Text(
          'Episodes you might like',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 14),
        
        CardList(playlist: podcasts),
      ],
    );
  }
}