import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> showAddToPlaylistModal(BuildContext context, String songId) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;

  if (userId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Silakan login terlebih dahulu')),
    );
    return;
  }

  final playlistsRes = await supabase
      .from('playlists')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false);

  final existingRes = await supabase
      .from('playlist_songs')
      .select('playlist_id')
      .eq('song_id', songId);

  final Set<String> addedPlaylistIds = existingRes
      .map<String>((row) => row['playlist_id'].toString())
      .toSet();

  if (!context.mounted) return;

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1E1E1E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (modalContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tambahkan ke playlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF282828),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                  title: const Text(
                    'Playlist Baru',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _showCreatePlaylistDialog(context, songId);
                  },
                ),

                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: playlistsRes.length,
                    itemBuilder: (_, index) {
                      final playlist = playlistsRes[index];
                      final playlistId = playlist['id'].toString();
                      final isAdded = addedPlaylistIds.contains(playlistId);

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            playlist['cover_url'] ?? 'https://picsum.photos/seed/pl/100',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 48,
                              height: 48,
                              color: const Color(0xFF282828),
                              child: const Icon(Icons.music_note, color: Colors.grey),
                            ),
                          ),
                        ),
                        title: Text(
                          playlist['title'] ?? '',
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: Icon(
                          isAdded ? Icons.check_circle : Icons.add_circle_outline,
                          color: isAdded ? const Color(0xFF1DB954) : Colors.grey,
                        ),
                        onTap: () async {
                          setModalState(() {
                            if (isAdded) {
                              addedPlaylistIds.remove(playlistId);
                            } else {
                              addedPlaylistIds.add(playlistId);
                            }
                          });

                          try {
                            if (isAdded) {
                              await supabase
                                  .from('playlist_songs')
                                  .delete()
                                  .eq('playlist_id', playlistId)
                                  .eq('song_id', songId);
                            } else {
                              await supabase.from('playlist_songs').insert({
                                'playlist_id': playlistId,
                                'song_id': songId,
                              });
                            }
                          } catch (e) {
                            setModalState(() {
                              if (isAdded) {
                                addedPlaylistIds.add(playlistId);
                              } else {
                                addedPlaylistIds.remove(playlistId);
                              }
                            });
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> _insertSongToPlaylist(
  BuildContext context, {
  required String playlistId,
  required String playlistTitle,
  required String songId,
}) async {
  try {
    await Supabase.instance.client.from('playlist_songs').upsert({
      'playlist_id': playlistId,
      'song_id': songId,
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ditambahkan ke "$playlistTitle"')),
    );
  } catch (e) {
    debugPrint('Error add to playlist: $e');
  }
}

Future<void> _showCreatePlaylistDialog(BuildContext context, String songId) async {
  final controller = TextEditingController();
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) return;

  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF282828),
      title: const Text('Beri nama playlist', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Playlist baru',
          hintStyle: TextStyle(color: Colors.grey),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () async {
            final title = controller.text.trim();
            if (title.isEmpty) return;
            Navigator.pop(dialogContext);

            final newPlaylist = await supabase
                .from('playlists')
                .insert({
                  'user_id': userId,
                  'title': title,
                  'category': 'user_created',
                  'type': 'music',
                })
                .select()
                .single();

            if (context.mounted) {
              await _insertSongToPlaylist(
                context,
                playlistId: newPlaylist['id'],
                playlistTitle: title,
                songId: songId,
              );
            }
          },
          child: const Text('Buat', style: TextStyle(color: Color(0xFF1DB954))),
        ),
      ],
    ),
  );
}