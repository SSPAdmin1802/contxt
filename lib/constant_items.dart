import 'package:contxt/screens/trendtalks/trendtalks_list_screen.dart';
import 'package:contxt/screens/post_audio_screens/audposts_homescreen.dart';
import 'package:contxt/screens/post_images_screens/imgposts_homescreen.dart';
import 'package:contxt/screens/post_videos_screens/vdoposts_homescreen.dart';
import 'package:contxt/screens/profile_screens/user_profile.dart';
import 'package:flutter/material.dart';

List<Widget> layoutScreens = [
  const TTListScreen(),
  const AudioListScreen(),
  const VideoListScreen(),
  const HomeScreen(),
  const UserProfileScreen(),
];
