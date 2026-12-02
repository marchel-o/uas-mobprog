import 'package:flutter/material.dart';

class CardList extends StatelessWidget{
  final bool isLoading;
  final List items;
  final String Function(int totalSeconds) formatDuration;
  
  const CardList({
    super.key,
    required this.isLoading,
    required this.items,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 145,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 145,
                  width: 145,
                  decoration: BoxDecoration(
                    color: const Color(0xFF282828),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (item['cover_url'] != null && item['cover_url'].toString().isNotEmpty)
                      ? Image.network(
                          item['cover_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.album,
                              size: 22,
                              color: Color(0xFF1DB954),
                            );
                          },
                        )
                      : const Icon(
                          Icons.album,
                          size: 22,
                          color: Color(0xFF1DB954),
                        ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['title'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['description']?.toString() ?? formatDuration(item['duration_second'] ?? 0),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
}