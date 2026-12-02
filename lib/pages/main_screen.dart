import 'package:flutter/material.dart';
import 'package:flutter_application_3/features/player/widgets/player_mini_bar.dart';
import 'package:flutter_application_3/home/screen.dart';
import 'package:flutter_application_3/library/library_page.dart';
import 'package:flutter_application_3/search/search_page.dart';
import 'package:flutter_application_3/widgets/custom_bottom_nav_bar.dart';
import 'package:flutter_application_3/pages/profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  
  final List<Widget> _pages = [
    HomeScreen(),
    const SearchPage(),
    const LibraryPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: _pages)),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PlayerMiniBar(),
          CustomBottomNavBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
          ),
        ],
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}