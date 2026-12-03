import 'package:flutter/material.dart';
import 'package:flutter_application_3/library/create_playlist_dialog.dart';
import 'package:flutter_application_3/library/download_store.dart';
import 'package:flutter_application_3/library/library_filter_chips.dart';
import 'package:flutter_application_3/library/library_header.dart';
import 'package:flutter_application_3/library/library_item_tile.dart';
import 'package:flutter_application_3/library/library_service.dart';
import 'package:flutter_application_3/library/playlist_detail_page.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _service = LibraryService();

  int _selectedFilter = 0;
  final List<String> _filters = const ['Playlist', 'Artis', 'Album', 'Downloaded'];

  bool _isLoading = true;
  String? _errorText;

  // Setiap item: {id, title, subtitle, type, coverUrl, pinned, isLikedSongs}
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    DownloadStore.load();
    _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      
      final results = await Future.wait([
        _service.fetchLikedSongsCount(),
        _service.fetchMyPlaylists(),
      ]);

      final likedCount = results[0] as int;
      final myPlaylists = results[1] as List<Map<String, dynamic>>;

      final items = <Map<String, dynamic>>[
        {
          'id': null, // "Liked Songs" bukan baris di tabel playlists
          'downloadKey': DownloadStore.likedSongsKey,
          'title': 'Liked Songs',
          'subtitle': 'Playlist • $likedCount lagu',
          'type': 'playlist',
          'coverUrl': null,
          'pinned': true,
          'isLikedSongs': true,
        },
        ...myPlaylists.map((p) => {
              'id': p['id'],
              'downloadKey': p['id'] as String,
              'title': p['title'],
              'subtitle': 'Playlist', // jumlah lagu di-load lazy di bawah
              'type': 'playlist',
              'coverUrl': p['cover_url'],
              'pinned': false,
              'isLikedSongs': false,
            }),
      ];

      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });

      // Isi jumlah lagu tiap playlist belakangan supaya list utama tampil
      // cepat tanpa harus menunggu N query sekaligus.
      _fillPlaylistSongCounts(myPlaylists);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = 'Gagal memuat Library. Periksa koneksi internetmu.';
      });
    }
  }

  Future<void> _fillPlaylistSongCounts(List<Map<String, dynamic>> myPlaylists) async {
    for (final playlist in myPlaylists) {
      final count = await _service.fetchPlaylistSongCount(playlist['id'] as String);
      if (!mounted) return;
      setState(() {
        final index = _items.indexWhere((item) => item['id'] == playlist['id']);
        if (index != -1) {
          _items[index]['subtitle'] = 'Playlist • $count lagu';
        }
      });
    }
  }

  List<Map<String, dynamic>> _filteredItems(Set<String> downloadedIds) {
    switch (_selectedFilter) {
      case 1: // Artis — belum ada sumber datanya sama sekali (lihat catatan
        return _items.where((item) => item['type'] == 'artist').toList();
      case 2: // Album — sama, belum ada sumber datanya
        return _items.where((item) => item['type'] == 'album').toList();
      case 3: // Downloaded — dari DownloadStore, bukan field 'type'
        return _items
            .where((item) => downloadedIds.contains(item['downloadKey']))
            .toList();
      default: // Playlist
        return _items;
    }
  }

  void _handleAddPlaylist() {
    CreatePlaylistDialog.show(
      context,
      onCreate: (name, description) async {
        final created = await _service.createPlaylist(
          title: name,
          description: description,
        );
        if (!mounted) return;
        setState(() {
          _items.insert(1, {
            // index 0 selalu "Liked Songs" yang di-pin
            'id': created['id'],
            'downloadKey': created['id'] as String,
            'title': created['title'],
            'subtitle': 'Playlist • 0 lagu',
            'type': 'playlist',
            'coverUrl': created['cover_url'],
            'pinned': false,
            'isLikedSongs': false,
          });
        });
      },
    );
  }

  void _openPlaylist(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaylistDetailPage(
          title: item['title'] as String,
          playlistId: item['id'] as String?,
          isLikedSongs: item['isLikedSongs'] as bool,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadLibrary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LibraryHeader(onAddTap: _handleAddPlaylist),
          const SizedBox(height: 16),
          LibraryFilterChips(
            filters: _filters,
            selectedIndex: _selectedFilter,
            onSelected: (index) => setState(() => _selectedFilter = index),
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator(color: Color(0xFF1DB954))),
            )
          else if (_errorText != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Text(_errorText!, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    TextButton(onPressed: _loadLibrary, child: const Text('Coba lagi')),
                  ],
                ),
              ),
            )
          else
            ValueListenableBuilder<Set<String>>(
              valueListenable: DownloadStore.downloadedIds,
              builder: (context, downloadedIds, _) {
                final items = _filteredItems(downloadedIds);
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'Belum ada item di kategori ini',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }
                return Column(
                  children: items
                      .map(
                        (item) => LibraryItemTile(
                          title: item['title'] as String,
                          subtitle: item['subtitle'] as String,
                          type: item['type'] as String,
                          coverUrl: item['coverUrl'] as String?,
                          isPinned: item['pinned'] as bool,
                          onTap: () => _openPlaylist(item),
                        ),
                      )
                      .toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}
