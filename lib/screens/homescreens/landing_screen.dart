import 'package:contxt/screens/homescreens/post_audio_screens/audposts_homescreen.dart';
import 'package:contxt/screens/homescreens/post_images_screens/imgposts_homescreen.dart';
import 'package:contxt/screens/homescreens/post_videos_screens/vdoposts_homescreen.dart';
import 'package:contxt/screens/upload/postupload.dart';
import 'package:flutter/material.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  late PageController _pageController;
  int _currentScreen = 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentScreen);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleSwipe(DragUpdateDetails details) {
    const double swipeThreshold = 50;

    if (details.primaryDelta! > swipeThreshold) {
      // Swipe left
      if (_currentScreen < 2) {
        _pageController.nextPage(
            duration: const Duration(milliseconds: 300), curve: Curves.ease);
      }
    } else if (details.primaryDelta! < -swipeThreshold) {
      // Swipe right
      if (_currentScreen > 0) {
        _pageController.previousPage(
            duration: const Duration(milliseconds: 300), curve: Curves.ease);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        leading: const Padding(
            padding: EdgeInsets.all(5.0), child: Center(child: Text('Contxt'))
            // Image.network('https://via.placeholder.com/50'), // Logo
            ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Handle notification button press
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () {
              // Handle add image button press
              Navigator.pushNamed(
                context,
                PostUploadScreen.routeName,
              );
            },
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragUpdate: _handleSwipe,
        child: PageView(
          controller: _pageController,
          onPageChanged: (value) {
            setState(() {
              _currentScreen = value;
            });
          },
          children: const [
            AudioListScreen(),
            HomeScreen(),
            VideoListScreen(),
          ],
        ),
      ),
    );
  }
}
