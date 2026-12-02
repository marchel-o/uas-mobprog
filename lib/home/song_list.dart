import 'package:flutter/material.dart';
import 'package:flutter_application_3/features/player/player_provider.dart';
import 'package:flutter_application_3/home/show_options_modal.dart';

class SongList extends StatelessWidget{
  final bool isLoading;
  final List songs;
  final Set<String> savedSongIds;
  final void Function(String songId) toggleSaveSong;
  final String Function(int totalSeconds) formatDuration;

  const SongList({
    super.key,
    required this.isLoading,
    required this.songs,
    required this.savedSongIds,
    required this.toggleSaveSong,
    required this.formatDuration,
  });
  
  Song _toSong(Map song) => Song(
        id: song['id']?.toString() ?? '',
        title: song['title']?.toString() ?? '',
        artistName: song['artist']?.toString() ?? '',
        albumTitle: '',
        coverUrl: song['cover_url']?.toString() ?? '',
        previewUrl: song['audio_url']?.toString() ?? '',
        durationSec: (song['duration_second'] as int?) ?? 0,
      );

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    final queue = [for (final item in songs) _toSong(item as Map)];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: songs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final song = songs[index];
        final songId = song['id'] as String;
        
        final isSaved = savedSongIds.contains(songId);

        return InkWell(
          onTap: () => PlayerProvider.instance.playSong(
            queue[index],
            queue: queue,
          ),
          borderRadius: BorderRadius.circular(8),
          child: Column(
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

                  Text(
                    formatDuration(song['duration_second']),
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12
                    ),
                  ),

                  const SizedBox(width: 16),

                  IconButton(
                    icon: Icon(!isSaved ? Icons.add_circle_outline : Icons.check_circle), 
                    iconSize: 18, 
                    color: isSaved ? Colors.green : Colors.white,
                    style: IconButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.all(4),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => toggleSaveSong(songId),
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
                        toggleSaveSong: () => toggleSaveSong(songId),
                        songId: songId,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}