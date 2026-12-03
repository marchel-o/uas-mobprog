import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';


class DownloadStore {
  static const likedSongsKey = 'liked_songs';
  static const _prefsKey = 'downloaded_playlist_ids';

  
  static final ValueNotifier<Set<String>> downloadedIds = ValueNotifier({});

  static bool _loaded = false;

  
  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    downloadedIds.value = (prefs.getStringList(_prefsKey) ?? []).toSet();
  }

  static bool isDownloaded(String id) => downloadedIds.value.contains(id);

  static Future<void> setDownloaded(String id, bool downloaded) async {
    final updated = Set<String>.of(downloadedIds.value);
    downloaded ? updated.add(id) : updated.remove(id);
    downloadedIds.value = updated;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, updated.toList());
  }
}
