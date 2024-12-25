import 'package:contxt/screens/homescreens/homescreen.dart';
import 'package:contxt/screens/homescreens/image_desc_screen.dart';
import 'package:contxt/screens/profile_screens/edit_profile.dart';
import 'package:contxt/screens/profile_screens/user_profile.dart';
import 'package:contxt/screens/upload/imagepostupload.dart';
import 'package:flutter/material.dart';

Route<dynamic> screenRoutes(RouteSettings settings) {
  switch (settings.name) {
    case HomeScreen.routeName:
      return MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      );
    case UserProfileScreen.routeName:
      return MaterialPageRoute(
        builder: (context) => const UserProfileScreen(),
      );
    case EditProfileScreen.routeName:
      final arguments = settings.arguments as Map<String, dynamic>;
      final name = arguments['name'];
      final uid = arguments['uid'];
      final bio = arguments['bio'];
      final phno = arguments['phno'];
      final profilePic = arguments['profilePic'];
      return MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          name: name,
          uid: uid,
          bio: bio,
          phno: phno,
          profilePic: profilePic,
        ),
      );
    case FullScreenImage.routeName:
      final arguments = settings.arguments as Map<String, dynamic>;
      final post = arguments['post'];
      return MaterialPageRoute(
        builder: (context) => FullScreenImage(
          post: post,
        ),
      );
    case PicPostUploadScreen.routeName:
      return MaterialPageRoute(
        builder: (context) => const PicPostUploadScreen(),
      );
    default:
      return MaterialPageRoute(
        builder: (context) => const Scaffold(
            body: Center(
          child: Text('Something went wrong!!!, please restart the app'),
        )),
      );
  }
}
