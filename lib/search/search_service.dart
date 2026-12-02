import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengambil data pencarian dari tabel `songs` di Supabase.
class SearchService {
  final SupabaseClient _client;

  SearchService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Nama genre di grid.
  static const _genreCodes = {
    'pop': 'pop',
    'rock': 'rock',
    'hip-hop': 'hiphop',
    'hiphop': 'hiphop',
    'jazz': 'jazz',
    'indie': 'indie',
    'dangdut': 'dangdut',
  };

  /// Mencari lagu yang judul atau artisnya mengandung [query]
  /// (tanpa membedakan huruf besar/kecil), maksimal 30 hasil.
  /// Kalau [query] sama dengan nama genre, lagu bergenre itu ikut dicari.
  Future<List<Map<String, dynamic>>> searchSongs(String query) async {
    // Karakter ini punya arti khusus di filter Supabase, jadi dibuang.
    final q = query.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
    if (q.isEmpty) return [];

    final filters = ['title.ilike.%$q%', 'artist.ilike.%$q%'];
    final genre = _genreCodes[q.toLowerCase()];
    if (genre != null) filters.add('genre.eq.$genre');

    final rows = await _client
        .from('songs')
        .select('id, title, artist, cover_url, audio_url, duration_second')
        .or(filters.join(','))
        .limit(30);

    return List<Map<String, dynamic>>.from(rows);
  }
}