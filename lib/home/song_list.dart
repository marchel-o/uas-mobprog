import 'package:flutter/material.dart';
import 'package:flutter_application_3/home/show_options_modal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SongList extends StatefulWidget{
  const SongList({super.key});

  @override
  State<SongList> createState() => _SongListState();
}

class _SongListState extends State<SongList>{
  final supabase = Supabase.instance.client;

  List songs = [];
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

      final songsResponse = await supabase.from('songs').select().order('play_count', ascending: false).limit(3);

      Set<String> fetchedSavedIds = {};
      if (userId != null) {
        final savedResponse = await supabase.from('user_saved_songs').select('song_id').eq('user_id', userId);

        fetchedSavedIds = savedResponse.map<String>((row) => row['song_id'] as String).toSet();
      }

      if (!mounted) return;
      setState(() {
        songs = List.from(songsResponse);
        savedSongIds = fetchedSavedIds;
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: songs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final song = songs[index];
        final songId = song['id'] as String;
        
        final isSaved = savedSongIds.contains(songId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFF282828),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (song['cover_url'] != null && song['cover_url'].toString().isNotEmpty)
                      ? Image.network(
                          song['cover_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.music_note,
                              size: 22,
                              color: Color(0xFF1DB954),
                            );
                          },
                        )
                      : const Icon(
                          Icons.music_note,
                          size: 22,
                          color: Color(0xFF1DB954),
                        ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(song['title']),
                      Text(
                        song['artist'], 
                        style: TextStyle(
                          color: Colors.grey
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  icon: Icon(!isSaved ? Icons.add_circle_outline : Icons.check_circle), 
                  iconSize: 18, 
                  color: isSaved ? Colors.green : Colors.white,
                  style: IconButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.all(4),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _toggleSaveSong(songId),
                ),

                const SizedBox(width: 16),

                IconButton(
                  icon: const Icon(Icons.more_vert), 
                  iconSize: 18, 
                  style: IconButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.all(4),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () { 
                    showSongOptionsModal(
                      context,
                      title: song['title'],
                      artist: song['artist'],
                      isSaved: isSaved,
                      toggleSaveSong: () => _toggleSaveSong(songId),
                    );
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}