import 'package:contxt/constant_items.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({super.key});
  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  int _page = 0;
  late PageController pageController; // for tabs animation

  @override
  void initState() {
    super.initState();
    pageController = PageController();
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
      body: PageView(
        controller: pageController,
        onPageChanged: onPageChanged,
        children: layoutScreens,
      ),
      bottomNavigationBar: CupertinoTabBar(items: <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(
            Icons.home,
            color: (_page == 0) ? Colors.black : Colors.blueGrey,
          ),
          label: '',
        ),
        BottomNavigationBarItem(
            icon: Icon(
              Icons.search,
              color: (_page == 1) ? Colors.black  : Colors.blueGrey,
            ),
            label: '',
            ),
        BottomNavigationBarItem(
            icon: Icon(
              Icons.add_circle,
              color: (_page == 2) ? Colors.black  : Colors.blueGrey,
            ),
            label: '',
            ),
        BottomNavigationBarItem(
          icon: Icon(
            Icons.favorite,
            color: (_page == 3) ? Colors.black  : Colors.blueGrey,
          ),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Icon(
            Icons.person,
            color: (_page == 4) ? Colors.black  : Colors.blueGrey,
          ),
          label: '',
        )
      ], onTap: navigationTapped),
    );
  }
}
