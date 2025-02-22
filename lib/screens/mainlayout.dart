import 'package:contxt/constant_items.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../commonutilities.dart';

class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({super.key});
  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  int _page = 2;
  late PageController pageController; // for tabs animation
  final Color color2 = const HSLColor.fromAHSL(1, 0, 0, 1).toColor();
  final Color color1 = const HSLColor.fromAHSL(1, 191, 0.05, 0.40).toColor();

  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: 2);
    ref.read(authRepositoryProvider).setCurUser();
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
  }

  void onPageChanged(int page) {
    setState(() {
      _page = page;
    });
  }

  void navigationTapped(int page) {
    //Animating Page
    pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.back1,
              AppColors.back2,
            ],
          ),
        ),
        child: PageView(
          physics: const NeverScrollableScrollPhysics(),
          controller: pageController,
          onPageChanged: onPageChanged,
          children: layoutScreens,
        ),
      ),
      bottomNavigationBar: CupertinoTabBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(
              Icons.assignment_outlined,
              color: (_page == 0)
                  ? const Color.fromARGB(239, 234, 76, 9)
                  : Colors.blueGrey,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.connect_without_contact,
              color: (_page == 1)
                  ? const Color.fromARGB(239, 234, 76, 9)
                  : Colors.blueGrey,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home,
              color: (_page == 2)
                  ? const Color.fromARGB(239, 234, 76, 9)
                  : Colors.blueGrey,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.forum_sharp,
              color: (_page == 3)
                  ? const Color.fromARGB(239, 234, 76, 9)
                  : Colors.blueGrey,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.sensor_occupied_sharp,
              color: (_page == 4)
                  ? const Color.fromARGB(239, 234, 76, 9)
                  : Colors.blueGrey,
            ),
            label: '',
          )
        ],
        onTap: navigationTapped,
        iconSize: 35,
      ),
    );
  }
}
