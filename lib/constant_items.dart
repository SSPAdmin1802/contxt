import 'package:contxt/screens/homescreens/landing_screen.dart';
import 'package:contxt/screens/pple_perspective/pple_prespect.dart';
import 'package:contxt/screens/profile_screens/user_profile.dart';
import 'package:contxt/screens/samvad/samvadlist_screen.dart';
import 'package:contxt/screens/trendtalks/trendtalks_list_screen.dart';
import 'package:flutter/material.dart';

List<Widget> layoutScreens = [
  const PeoplePerspectiveScreen(),
  const TTListScreen(),
  const LandingScreen(),
  const SamvadListScreen(),
  const UserProfileScreen(),
];

Map reactions = {
  'Best': 'assets/icons/reaction_best.png',
  'Good': 'assets/icons/reaction_better.png',
  'Angry': 'assets/icons/reaction_worst.png',
  'Reports': 'assets/icons/reaction_report.png',
  'Suggestion': 'assets/icons/reaction_ask.png',
  'Message': 'assets/icons/chat_icon.png',
  // 'Share': 'assets/icons/reaction_share.png',
};
