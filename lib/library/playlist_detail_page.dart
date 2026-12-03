import 'package:flutter/material.dart';
import 'package:flutter_application_3/features/player/player_provider.dart';
import 'package:flutter_application_3/library/download_store.dart';
import 'package:flutter_application_3/library/library_service.dart';
import 'package:flutter_application_3/library/playlist_action_bar.dart';
import 'package:flutter_application_3/library/playlist_header.dart';
import 'package:flutter_application_3/library/song_tile.dart';


class PlaylistDetailPage extends StatefulWidget {
  final String title;

  
  final String? playlistId;

  
  final bool isLikedSongs;

  const PlaylistDetailPage({
    super.key,
    required this.title,
    this.playlistId,
    this.isLikedSongs = false,
  }) : assert(
          isLikedSongs || playlistId != null,
          'playlistId wajib diisi kalau bukan halaman Liked Songs',
        );

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  final _service = LibraryService();

  bool _isLoading = true;
  String? _errorText;

  List<Map<String, dynamic>> _songs = [];

  
  String get _downloadKey => widget.playlistId ?? DownloadStore.likedSongsKey;

  @override
  void initState() {
    super.initState();
    DownloadStore.load();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final songs = widget.isLikedSongs
          ? await _service.fetchLikedSongs()
          : await _service.fetchPlaylistSongs(widget.playlistId!);

      if (!mounted) return;
      setState(() {
        _songs = songs;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = 'Gagal memuat lagu. Periksa koneksi internetmu.';
      });
    }
  }

  
  Song _toSong(Map<String, dynamic> song) => Song(
        id: song['id']?.toString() ?? '',
        title: song['title']?.toString() ?? '',
        artistName: song['artist']?.toString() ?? '',
        albumTitle: '',
        coverUrl: song['cover_url']?.toString() ?? '',
        previewUrl: song['audio_url']?.toString() ?? '',
        durationSec: (song['duration_second'] as int?) ?? 0,
      );

  String get _totalDurationLabel {
    final totalSeconds = _songs.fold<int>(
      0,
      (sum, song) => sum + ((song['duration_second'] as int?) ?? 0),
    );
    final minutes = totalSeconds ~/ 60;
    if (minutes < 60) return '$minutes mnt';
    return '${minutes ~/ 60} j ${minutes % 60} mnt';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
            : _errorText != null
                ? _buildError()
                : _buildContent(),
      ),
    );
  }

  Widget _buildError() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
          alignment: Alignment.topLeft,
        ),
        const Spacer(),
        Text(_errorText!, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        TextButton(onPressed: _loadSongs, child: const Text('Coba lagi')),
        const Spacer(),
      ],
    );
  }

  Widget _buildContent() {
    // queue dibentuk sekali di sini, sama seperti `queue` di song_list.dart,
    // supaya tombol next/previous di player jalan di sepanjang isi playlist.
    final queue = [for (final song in _songs) _toSong(song)];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        PlaylistHeader(
          title: widget.title,
          creator: 'Kamu',
          songCount: _songs.length,
          totalDuration: _totalDurationLabel,
        ),
        const SizedBox(height: 20),
        
        AnimatedBuilder(
          animation: Listenable.merge([PlayerProvider.instance, DownloadStore.downloadedIds]),
          builder: (context, _) {
            return PlaylistActionBar(
              isDownloaded: DownloadStore.isDownloaded(_downloadKey),
              isShuffleOn: PlayerProvider.instance.shuffleOn,
              onDownloadTap: () => DownloadStore.setDownloaded(
                _downloadKey,
                !DownloadStore.isDownloaded(_downloadKey),
              ),
              onShuffleTap: () => PlayerProvider.instance.toggleShuffle(),
              onPlayTap: queue.isEmpty
                  ? () {}
                  : () => PlayerProvider.instance.playSong(queue.first, queue: queue),
            );
          },
        ),
        const SizedBox(height: 16),
        if (_songs.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('Belum ada lagu di sini', style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          AnimatedBuilder(
            animation: PlayerProvider.instance,
            builder: (context, _) {
              final currentId = PlayerProvider.instance.currentSong?.id;
              final isPlayerActive = PlayerProvider.instance.isPlaying;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _songs.length,
                itemBuilder: (context, index) {
                  final song = _songs[index];
                  final isThisPlaying = isPlayerActive && queue[index].id == currentId;

                  return SongTile(
                    number: index + 1,
                    title: song['title'] as String,
                    artist: song['artist'] as String,
                    isPlaying: isThisPlaying,
                    onTap: () => PlayerProvider.instance.playSong(
                      queue[index],
                      queue: queue,
                    ),
                    onMoreTap: () {
                      // TODO: integrasikan dengan menu aksi lagu (hapus dari
                      // playlist via _service.removeSongFromPlaylist, dsb.)
                    },
                  );
                },
              );
            },
          ),
      ],
    );
  }
}
