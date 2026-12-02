import 'package:flutter/material.dart';
import 'package:flutter_application_3/widgets/profile_avatar.dart';

class HomeTopBar extends StatelessWidget{
  final String currentCategory;
  final ValueChanged<String> onCategoryChanged;
  
  const HomeTopBar({
    super.key,
    required this.currentCategory,
    required this.onCategoryChanged,
  });
  
  @override
  Widget build(BuildContext context) {
    final categories = ['Semua', 'Musik', 'Podcast'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const ProfileAvatar(),
        
        const SizedBox(width: 12),

        Expanded(
          child: SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                bool isSelected = category == currentCategory;
                return GestureDetector(
                  onTap: () => onCategoryChanged(category),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green : Color(0xFF282828),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Color(0xFF282828) : Colors.white,
                      ),
                    ),
                  ),
                );
                
              },
            ),
          ), 
        ),
      ],
    );
  }
}