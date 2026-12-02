import 'package:flutter/material.dart';
import 'package:flutter_application_3/home/add_to_playlist_modal.dart';

void showSongOptionsModal(
  BuildContext context, {
  required String title,
  required String artist,
  required bool isSaved,
  required VoidCallback toggleSaveSong,
  required String songId,
}) {
  final options = [
    (
      Icons.add_circle_outline,
      Colors.white,
      "Tambahkan ke playlist",
      () => showAddToPlaylistModal(context, songId),
    ),
    (
      isSaved ? Icons.favorite : Icons.favorite_border,
      isSaved ? Colors.red : Colors.white,
      isSaved ? "Hapus dari suka" : "Sukai lagu",
      () => toggleSaveSong(),
    ),
  ];

  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    backgroundColor: const Color(0xFF282828),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            artist,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white12, height: 26),

              for (final (icon, color, text, func) in options)
                ListTile(
                  leading: Icon(icon, color: color),
                  title: Text(
                    text,
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    func();
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}