import 'package:flutter/material.dart';
import 'package:flutter_application_3/features/player/player_provider.dart';
import 'package:flutter_application_3/home/show_options_modal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ShowAllScreen extends StatefulWidget {
  final String title;
  final String table;
  final String type;
  final Set<String> savedSongIds;
  final void Function(String songId) toggleSaveSong;
  final String Function(int totalSeconds) formatDuration;
  final String? category;

  const ShowAllScreen({
    super.key,
    required this.title,
    required this.table,
    required this.type,
    required this.savedSongIds,
    required this.toggleSaveSong,
    required this.formatDuration,
    this.category,
  });

  @override
  State<ShowAllScreen> createState() => _ShowAllScreenState();
}

class _ShowAllScreenState extends State<ShowAllScreen> {
  final supabase = Supabase.instance.client;
  List items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      var query = supabase.from(widget.table).select().eq('type', widget.type);

      if (widget.table == 'playlists' && widget.category != null) query = query.eq('category', widget.category!);

      final data = widget.table == 'songs'
          ? await query.order('play_count', ascending: false).limit(15)
          : await query.order('created_at', ascending: false).limit(15);

      if (!mounted) return;
      setState(() {
        items = List.from(data);
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetch all: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Song _toSong(Map song) => Song(
        id: song['id']?.toString() ?? '',
        title: song['title']?.toString() ?? '',
        artistName: song['artist']?.toString() ?? '',
        albumTitle: widget.title,
        coverUrl: song['cover_url']?.toString() ?? '',
        previewUrl: song['audio_url']?.toString() ?? '',
        durationSec: (song['duration_second'] as int?) ?? 0,
      );

  @override
  Widget build(BuildContext context) {
    final queue = widget.table == 'songs'
        ? [for (final item in items) _toSong(item as Map)]
        : const <Song>[];

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : widget.table == 'playlists'
              ? GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['cover_url'] ?? '',
                            width: double.infinity,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['title'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          item['description'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    );
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final song = items[index];
                    final songId = song['id'] as String;
                    
                    final isSaved = widget.savedSongIds.contains(songId);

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
                                widget.formatDuration(song['duration_second']),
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
                                onPressed: () {
                                  widget.toggleSaveSong(songId);
                                  setState(() {});
                                },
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
                                    toggleSaveSong: () {
                                      widget.toggleSaveSong(songId);
                                      setState(() {});
                                    },
                                    songId: song['id'],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}