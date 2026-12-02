import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengambil data pencarian dari tabel `songs` di Supabase.
class SearchService {
  final SupabaseClient _client;

  SearchService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Mencari lagu yang judul atau artisnya mengandung [query]
  /// (tanpa membedakan huruf besar/kecil), maksimal 30 hasil.
  Future<List<Map<String, dynamic>>> searchSongs(String query) async {
    // Karakter ini punya arti khusus di filter Supabase, jadi dibuang.
    final q = query.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
    if (q.isEmpty) return [];

    final rows = await _client
        .from('songs')
        .select('id, title, artist, cover_url')
        .or('title.ilike.%$q%,artist.ilike.%$q%')
        .limit(30);

    return List<Map<String, dynamic>>.from(rows);
  }
}