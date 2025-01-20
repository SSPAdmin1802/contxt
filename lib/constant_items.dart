import 'package:contxt/screens/pple_perspective/pple_prespect.dart';
import 'package:contxt/screens/samvad/landingscreen.dart';
import 'package:contxt/screens/trendtalks/trendtalks_list_screen.dart';
import 'package:contxt/screens/post_audio_screens/audposts_homescreen.dart';
import 'package:contxt/screens/post_videos_screens/vdoposts_homescreen.dart';
import 'package:flutter/material.dart';

List<Widget> layoutScreens = [
  const SamvadListScreen(),
  const TTListScreen(),
  const AudioListScreen(),
  const VideoListScreen(),
  const PeoplePerspectiveScreen(),
];
