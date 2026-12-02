import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_3/features/player/player_provider.dart';
import 'package:flutter_application_3/search/empty_search_state.dart';
import 'package:flutter_application_3/search/genre_grid.dart';
import 'package:flutter_application_3/search/recent_search_item.dart';
import 'package:flutter_application_3/search/search_bar_widget.dart';
import 'package:flutter_application_3/search/search_filter_tabs.dart';
import 'package:flutter_application_3/search/search_result_tile.dart';
import 'package:flutter_application_3/search/search_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SearchPage — halaman Search & Browse.
/// Kata kunci kosong  -> tampil riwayat + grid genre.
/// Kata kunci terisi  -> tampil filter tabs + hasil dari Supabase.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _kRecent = 'recent_searches';

  final TextEditingController _controller = TextEditingController();
  final SearchService _service = SearchService();
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  int _filterIndex = 0;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _songs = [];

  // Tidak ada data album di database, jadi chip Album tidak ditampilkan.
  final List<String> _filters = const ['Semua', 'Lagu', 'Artis'];

  // Nilai awal riwayat, dipakai sampai pengguna punya riwayat sendiri.
  final List<String> _recent = ['Rihanna', 'Frank Ocean', 'Arctic Monkeys'];

  final List<Map<String, dynamic>> _genres = const [
    {'title': 'Pop', 'color': Colors.pink},
    {'title': 'Rock', 'color': Colors.red},
    {'title': 'Hip-Hop', 'color': Colors.orange},
    {'title': 'Jazz', 'color': Colors.indigo},
    {'title': 'Indie', 'color': Colors.teal},
    {'title': 'Dangdut', 'color': Colors.purple},
  ];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ---------- Riwayat (disimpan di penyimpanan lokal) ----------

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_kRecent);
    if (saved != null && mounted) {
      setState(() {
        _recent
          ..clear()
          ..addAll(saved);
      });
    }
  }

  Future<void> _saveRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecent, _recent);
  }

  // ---------- Pencarian ----------

  /// Gabungan hasil sesuai chip filter yang aktif.
  /// Daftar artis diturunkan dari kolom `artist` pada lagu yang cocok.
  List<Map<String, dynamic>> get _results {
    final q = _query.trim().toLowerCase();

    final songItems = _songs
        .map((s) => <String, dynamic>{
              'id': s['id']?.toString() ?? '',
              'title': s['title'] as String,
              'artist': s['artist'] as String,
              'subtitle': 'Lagu • ${s['artist']}',
              'imageUrl': (s['cover_url'] as String?) ?? '',
              'audioUrl': (s['audio_url'] as String?) ?? '',
              'durationSec': (s['duration_second'] as int?) ?? 0,
              'type': SearchResultType.song,
            })
        .toList();

    final artists = <String, Map<String, dynamic>>{};
    for (final s in _songs) {
      final name = s['artist'] as String;
      if (!name.toLowerCase().contains(q)) continue;
      artists.putIfAbsent(
        name,
        () => <String, dynamic>{
          'title': name,
          'subtitle': 'Artis',
          'imageUrl': (s['cover_url'] as String?) ?? '',
          'type': SearchResultType.artist,
        },
      );
    }
    final artistItems = artists.values.toList();

    switch (_filterIndex) {
      case 1:
        return songItems;
      case 2:
        return artistItems;
      default:
        return [...songItems, ...artistItems];
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();

    if (q.isEmpty) {
      _requestId++; // batalkan permintaan yang masih berjalan
      setState(() {
        _query = value;
        _filterIndex = 0;
        _songs = [];
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _query = value;
      _loading = true;
      _error = null;
    });
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(q));
  }

  Future<void> _search(String q) async {
    final id = ++_requestId;
    try {
      final rows = await _service.searchSongs(q);
      if (!mounted || id != _requestId) return; // hasil basi, abaikan
      setState(() {
        _songs = rows;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _songs = [];
        _loading = false;
        _error = 'Gagal memuat hasil. Periksa koneksi internetmu.';
      });
    }
  }

  // Dipakai saat riwayat / genre ditekan: isi kolom pencarian dari kode.
  void _setQuery(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _onQueryChanged(text);
  }

  void _onSubmitted(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    setState(() {
      _recent.remove(text);
      _recent.insert(0, text);
      if (_recent.length > 10) _recent.removeLast();
    });
    _saveRecent();
  }

  // ---------- Tampilan ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Cari',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SearchBarWidget(
                controller: _controller,
                onChanged: _onQueryChanged,
                onSubmitted: _onSubmitted,
              ),
            ),
            Expanded(
              child: _query.trim().isEmpty ? _buildBrowse() : _buildResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowse() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_recent.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Pencarian terakhir',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final keyword in _recent.take(3))
              RecentSearchItem(
                keyword: keyword,
                onTap: () => _setQuery(keyword),
                onDelete: () {
                  setState(() => _recent.remove(keyword));
                  _saveRecent();
                },
              ),
          ],
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Jelajahi semua',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GenreGrid(
            genres: _genres,
            onGenreTap: _setQuery,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      children: [
        const SizedBox(height: 4),
        SearchFilterTabs(
          filters: _filters,
          initialIndex: _filterIndex,
          onChanged: (i) => setState(() => _filterIndex = i),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildResultBody()),
      ],
    );
  }

  Widget _buildResultBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 16),
          ),
        ),
      );
    }

    final results = _results;
    if (results.isEmpty) {
      return EmptySearchState(query: _query.trim());
    }

    Song toSong(Map<String, dynamic> item) => Song(
          id: item['id'] as String,
          title: item['title'] as String,
          artistName: item['artist'] as String,
          albumTitle: '',
          coverUrl: item['imageUrl'] as String,
          previewUrl: item['audioUrl'] as String,
          durationSec: item['durationSec'] as int,
        );

    final songQueue = results
        .where((item) => item['type'] == SearchResultType.song)
        .map(toSong)
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        return SearchResultTile(
          title: item['title'] as String,
          subtitle: item['subtitle'] as String,
          imageUrl: item['imageUrl'] as String,
          type: item['type'] as SearchResultType,
          onTap: () {
            if (item['type'] == SearchResultType.song) {
              PlayerProvider.instance.playSong(toSong(item), queue: songQueue);
              return;
            }
            debugPrint('Buka: ${item['title']}');
          },
        );
      },
    );
  }
}