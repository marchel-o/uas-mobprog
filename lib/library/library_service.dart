import 'package:supabase_flutter/supabase_flutter.dart';

/// LibraryService — semua akses Supabase untuk halaman Library & Playlist.
///
/// Dua sumber data yang dipakai (hasil diskusi tim):
/// - "Liked Songs"  -> SELALU dari tabel `user_saved_songs` (join ke `songs`),
///                     konsisten dengan tombol hati di Home (lib/home/song_list.dart).
/// - Playlist biasa -> SELALU dari tabel `playlists` (category = 'user_created',
///                     milik user yang login) + `playlist_songs` (join ke `songs`).
///
/// Baris "Liked Songs" yang sempat ikut ter-seed di tabel `playlists`
/// (category: 'recent', user_id: null) TIDAK dipakai oleh service ini.
/// Tolong diingatkan ke yang pegang seed data supaya baris itu dibuang, karena
/// category 'recent' bisa ikut muncul di rail "Recently Played" Home untuk
/// semua user.
class LibraryService {
  final SupabaseClient _client;

  LibraryService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  // ---------------- Liked Songs ----------------

  /// Jumlah lagu yang disukai user, untuk subtitle "Playlist • N lagu".
  Future<int> fetchLikedSongsCount() async {
    final userId = _userId;
    if (userId == null) return 0;

    final rows = await _client
        .from('user_saved_songs')
        .select('song_id')
        .eq('user_id', userId);

    return (rows as List).length;
  }

  /// Daftar lagu yang disukai user, lengkap datanya dari tabel `songs`.
  /// Diurutkan dari yang paling baru disukai.
  Future<List<Map<String, dynamic>>> fetchLikedSongs() async {
    final userId = _userId;
    if (userId == null) return [];

    // `songs(*)` mengambil semua kolom lagu lewat relasi foreign key.
    final rows = await _client
        .from('user_saved_songs')
        .select('created_at, songs(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(
      (rows as List).map((row) => Map<String, dynamic>.from(row['songs'] as Map)),
    );
  }

  // ---------------- Playlist milik user ----------------

  /// Playlist buatan user sendiri (tidak termasuk playlist editorial Home
  /// seperti Discover Weekly / Daily Mix, yang category-nya bukan
  /// 'user_created').
  Future<List<Map<String, dynamic>>> fetchMyPlaylists() async {
    final userId = _userId;
    if (userId == null) return [];

    final rows = await _client
        .from('playlists')
        .select('id, title, description, cover_url, created_at')
        .eq('user_id', userId)
        .eq('category', 'user_created')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(rows as List);
  }

  /// Jumlah lagu di satu playlist, untuk subtitle "Playlist • N lagu".
  Future<int> fetchPlaylistSongCount(String playlistId) async {
    final rows = await _client
        .from('playlist_songs')
        .select('song_id')
        .eq('playlist_id', playlistId);
    return (rows as List).length;
  }

  /// Detail satu playlist (judul, deskripsi, cover).
  Future<Map<String, dynamic>> fetchPlaylistDetail(String playlistId) async {
    final row = await _client
        .from('playlists')
        .select('id, title, description, cover_url')
        .eq('id', playlistId)
        .single();
    return Map<String, dynamic>.from(row);
  }

  /// Daftar lagu dalam satu playlist, terurut sesuai `position`.
  Future<List<Map<String, dynamic>>> fetchPlaylistSongs(String playlistId) async {
    final rows = await _client
        .from('playlist_songs')
        .select('position, songs(*)')
        .eq('playlist_id', playlistId)
        .order('position', ascending: true);

    return List<Map<String, dynamic>>.from(
      (rows as List).map((row) => Map<String, dynamic>.from(row['songs'] as Map)),
    );
  }

  /// Membuat playlist baru untuk user yang login. Melempar [StateError] kalau
  /// belum login, dan [PostgrestException] kalau insert ke Supabase gagal.
  Future<Map<String, dynamic>> createPlaylist({
    required String title,
    String? description,
  }) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('Harus login untuk membuat playlist');
    }

    final row = await _client
        .from('playlists')
        .insert({
          'user_id': userId,
          'title': title,
          'description': (description == null || description.isEmpty) ? null : description,
          'category': 'user_created',
          'type': 'music',
        })
        .select('id, title, description, cover_url, created_at')
        .single();

    return Map<String, dynamic>.from(row);
  }

  /// Menambahkan satu lagu ke playlist. `position` otomatis diisi di
  /// urutan paling akhir.
  Future<void> addSongToPlaylist({
    required String playlistId,
    required String songId,
  }) async {
    final existing = await _client
        .from('playlist_songs')
        .select('position')
        .eq('playlist_id', playlistId)
        .order('position', ascending: false)
        .limit(1);

    final nextPosition = (existing as List).isEmpty
        ? 0
        : (existing.first['position'] as int) + 1;

    await _client.from('playlist_songs').insert({
      'playlist_id': playlistId,
      'song_id': songId,
      'position': nextPosition,
    });
  }

  /// Menghapus satu lagu dari playlist.
  Future<void> removeSongFromPlaylist({
    required String playlistId,
    required String songId,
  }) async {
    await _client
        .from('playlist_songs')
        .delete()
        .match({'playlist_id': playlistId, 'song_id': songId});
  }
}
