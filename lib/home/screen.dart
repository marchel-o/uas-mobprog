import 'package:flutter/material.dart';
import 'package:flutter_application_3/home/card_list.dart';
import 'package:flutter_application_3/home/show_all.dart';
import 'package:flutter_application_3/home/song_list.dart';
import 'package:flutter_application_3/home/tile_list.dart';
import 'package:flutter_application_3/home/topbar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget{
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>{
  final supabase = Supabase.instance.client;
  String currentCategory = 'Semua';
  List musicList = [];
  List podcastList = [];

  List recentMusic = [];
  List madeForYouMusic = [];
  List userMusicPlaylist = [];

  List podcastPlaylist = [];

  Set<String> savedSongIds = {};
  bool isLoading = true;

  @override
  void initState(){
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final results = await Future.wait([
        supabase.from('songs').select().eq('type', 'music').order('play_count', ascending: false).limit(3),
        supabase.from('songs').select().eq('type', 'podcast').order('play_count', ascending: false).limit(3),

        supabase.from('playlists').select().eq('type', 'music').eq('category', 'recent').limit(6),
        supabase.from('playlists').select().eq('type', 'music').eq('category', 'made_for_you').limit(3),
        supabase.from('playlists').select().eq('type', 'music').eq('category', 'user_created').limit(3),

        supabase.from('playlists').select().eq('type', 'podcast').limit(3),

        if (userId != null) supabase.from('user_saved_songs').select('song_id').eq('user_id', userId),
      ]);

      if (!mounted) return;
      setState(() {
        musicList = List.from(results[0]);
        podcastList = List.from(results[1]);

        recentMusic = List.from(results[2]);
        madeForYouMusic = List.from(results[3]);
        userMusicPlaylist = List.from(results[4]);

        podcastPlaylist = List.from(results[5]);

        if (results.length > 6) savedSongIds = results[6].map<String>((row) => row['song_id'] as String).toSet();
        
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error load data: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _toggleSaveSong(String songId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login dulu untuk menyimpan lagu')),
      );
      return;
    }

    final isCurrentlySaved = savedSongIds.contains(songId);

    setState(() {
      isCurrentlySaved ? savedSongIds.remove(songId) : savedSongIds.add(songId);
    });

    ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          isCurrentlySaved ? 'Removed from Liked Songs' : 'Added to Liked Songs',
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );

    try {
      if (isCurrentlySaved) {
        await supabase.from('user_saved_songs').delete().match({'user_id': userId, 'song_id': songId});
      } else {
        await supabase.from('user_saved_songs').insert({'user_id': userId, 'song_id': songId});
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isCurrentlySaved ? savedSongIds.add(songId) : savedSongIds.remove(songId);
      });
      debugPrint('Gagal update status saved: $e');
    }
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final bool showPodcast = currentCategory == 'Semua' || currentCategory == 'Podcast';
    final bool showMusic = currentCategory == 'Semua' || currentCategory == 'Musik';

    Widget titleAndShowAll(String title, VoidCallback onShowAll) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: onShowAll,
            child: const Text(
              'Show all',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        HomeTopBar(
          currentCategory: currentCategory,
          onCategoryChanged: (category) => setState(() => currentCategory = category)
        ),

        const SizedBox(height: 16),

        if (showMusic) ...[

          TileList(isLoading: isLoading, playlists: recentMusic),

          const SizedBox(height: 28),

          titleAndShowAll('Made For You', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShowAllScreen(
                  title: 'Made For You',
                  table: 'playlists',
                  type: 'music',
                  category: 'made_for_you',
                  savedSongIds: savedSongIds,
                  toggleSaveSong: _toggleSaveSong,
                  formatDuration: _formatDuration,
                ),
              ),
            );
          }),

          const SizedBox(height: 14),

          CardList(isLoading: isLoading, items: madeForYouMusic, formatDuration: _formatDuration),

          const SizedBox(height: 28),

          titleAndShowAll('Sering Diputar', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShowAllScreen(
                  title: 'Sering Diputar',
                  table: 'songs',
                  type: 'music',
                  savedSongIds: savedSongIds,
                  toggleSaveSong: _toggleSaveSong,
                  formatDuration: _formatDuration,
                ),
              ),
            );
          }),

          const SizedBox(height: 14),

          SongList(
            isLoading: isLoading,
            songs: musicList,
            savedSongIds: savedSongIds,
            toggleSaveSong: _toggleSaveSong,
            formatDuration: _formatDuration,
          ),

          const SizedBox(height: 28),
        ],

        if (showPodcast) ...[
          titleAndShowAll('Episodes you might like', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShowAllScreen(
                  title: 'Episodes you might like',
                  table: 'songs',
                  type: 'podcast',
                  savedSongIds: savedSongIds,
                  toggleSaveSong: _toggleSaveSong,
                  formatDuration: _formatDuration,
                ),
              ),
            );
          }),

          const SizedBox(height: 14),
          
          CardList(isLoading: isLoading, items: podcastList, formatDuration: _formatDuration,),
        ]
      ],
    );
  }
}