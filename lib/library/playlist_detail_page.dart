import 'package:flutter/material.dart';
import 'package:flutter_application_3/library/library_service.dart';
import 'package:flutter_application_3/library/playlist_action_bar.dart';
import 'package:flutter_application_3/library/playlist_header.dart';
import 'package:flutter_application_3/library/song_tile.dart';

/// PlaylistDetailPage — halaman detail satu playlist, ATAU halaman
/// "Liked Songs" (lihat [isLikedSongs]). Dibuka dari LibraryItemTile lewat
/// Navigator.push, jadi halaman ini punya Scaffold + AppBar sendiri.
class PlaylistDetailPage extends StatefulWidget {
  final String title;

  /// Id baris di tabel `playlists`. Null kalau ini halaman Liked Songs,
  /// karena Liked Songs bukan baris di tabel `playlists`.
  final String? playlistId;

  /// true -> lagu diambil dari `user_saved_songs` (Liked Songs).
  /// false -> lagu diambil dari `playlist_songs` berdasarkan [playlistId].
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
  bool _isDownloaded = false;
  bool _isShuffleOn = false;
  int _playingIndex = -1;

  List<Map<String, dynamic>> _songs = [];

  @override
  void initState() {
    super.initState();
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
        PlaylistActionBar(
          isDownloaded: _isDownloaded,
          isShuffleOn: _isShuffleOn,
          onDownloadTap: () => setState(() => _isDownloaded = !_isDownloaded),
          onShuffleTap: () => setState(() => _isShuffleOn = !_isShuffleOn),
          onPlayTap: () => setState(() => _playingIndex = 0),
          // TODO: sambungkan ke PlayerProvider.instance.playSong(...) milik
          // Anggota 3 begitu Song model dipindah keluar dari folder dev/.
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
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _songs.length,
            itemBuilder: (context, index) {
              final song = _songs[index];
              return SongTile(
                number: index + 1,
                title: song['title'] as String,
                artist: song['artist'] as String,
                isPlaying: index == _playingIndex,
                onTap: () => setState(() => _playingIndex = index),
                onMoreTap: () {
                  // TODO: integrasikan dengan menu aksi lagu (hapus dari
                  // playlist via _service.removeSongFromPlaylist, dsb.)
                },
              );
            },
          ),
      ],
    );
  }
}
