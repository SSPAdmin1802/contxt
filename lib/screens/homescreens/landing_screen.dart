import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/screens/homescreens/post_audio_screens/audposts_homescreen.dart';
import 'package:contxt/screens/homescreens/post_images_screens/imgposts_homescreen.dart';
import 'package:contxt/screens/homescreens/post_videos_screens/vdoposts_homescreen.dart';
import 'package:contxt/screens/upload/postupload.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../widgets/appbar.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  late PageController _pageController;
  int _currentScreen = 1;
  late Contxtuser user;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentScreen);
    usrfetch();
  }

  usrfetch() async {
    final userdata =
        await ref.read(authRepositoryProvider).getCurrentUserData();
    if (userdata != null) {
      if (mounted) {
        setState(() {
          loading = false;
          user = userdata;
        });
      }
    }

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

  void showFeedbackDialog(BuildContext context) {
    final TextEditingController feedbackController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Send Feedback'),
          content: SizedBox(
            height: MediaQuery.of(context).size.height *
                0.2, // Half the screen height
            width: MediaQuery.of(context).size.width,
            child: Center(
              // Center the content vertically and horizontally
              child: TextField(
                controller: feedbackController,
                maxLines: 8, // Allow multiple lines of text
                decoration: const InputDecoration(
                  hintText: 'Enter your feedback here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                String ress = await ref
                    .read(authRepositoryProvider)
                    .sendFeedback(feedbackController.text);
                if (!context.mounted) return;
                if (ress == 'Success') {
                  showSnackBar(
                      context: context,
                      content:
                          'Thankyou!!!. Your feedback will be considered for future updates.');
                } else {
                  showSnackBar(
                      context: context,
                      content: 'Failed to send feedback, please try again');
                }
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(child: CircularProgressIndicator())
        : Scaffold(
            appBar: GradientAppBar(
              colors: const [
                AppColors.back1, AppColors.back2
                // Color(0xff71c3f7),
              ],
              title: InkWell(
                onTap: () {
                  showFeedbackDialog(context);
                },
                child: Image.asset(
                  'assets/images/contxtwrd_logo.png',
                  color: const Color.fromARGB(239, 234, 76, 9),
                  height: 60,
                  width: 100,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.workspace_premium,
                    size: 30,
                    color: Color.fromARGB(239, 234, 76, 9),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible:
                          false, // Prevent dismissing by tapping outside
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text('StarBoard'),
                          content: const SizedBox(
                            height: 60,
                            width: 300,
                            child: Column(
                              children: [
                                Text('Results will be anounced soon...'),
                                Text(
                                  'If you cant see the StarBoard try updating the app.',
                                  style: TextStyle(
                                      color: Color.fromARGB(97, 0, 0, 0)),
                                ),
                              ],
                            ),
                          ),
                          actions: <Widget>[
                            // You can add buttons here if needed, e.g., a "Cancel" button
                            TextButton(
                              child: const Text('Close'),
                              onPressed: () {
                                Navigator.of(dialogContext)
                                    .pop(); // Dismiss the dialog
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.photo_library_outlined,
                      size: 30, color: Color.fromARGB(239, 234, 76, 9)),
                  onPressed: () {
                    // Handle add image button press
                    Navigator.pushNamed(
                      context,
                      PostScreen.routeName,
                    );
                  },
                ),
              ],
            ),
            body:
                // user == null
                //     ? const Center(
                //         child: CircularProgressIndicator(
                //           color: Colors.red,
                //         ),
                //       )
                //     :
                GestureDetector(
              onHorizontalDragUpdate: _handleSwipe,
              child: PageView(
                controller: _pageController,
                onPageChanged: (value) async {
                  setState(() {
                    _currentScreen = value;
                  });
                },
                children: [
                  AudioListScreen(
                    user: user,
                  ),
                  HomeScreen(user: user),
                  VideoListScreen(
                    user: user,
                  ),
                ],
              ),
            ),
          );
  }
}
