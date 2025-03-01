// import 'package:contxt/screens/homescreens/post_images_screens/imgposts_homescreen.dart';
import 'package:contxt/screens/homescreens/post_images_screens/image_desc_screen.dart';
import 'package:contxt/screens/profile_screens/edit_profile.dart';
import 'package:contxt/screens/profile_screens/user_profile.dart';
import 'package:contxt/screens/upload/postupload.dart';
import 'package:flutter/material.dart';

Route<dynamic> screenRoutes(RouteSettings settings) {
  switch (settings.name) {
    // case HomeScreen.routeName:
    //   return MaterialPageRoute(

    //     builder: (context) => const HomeScreen(),
    //   );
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
      final dob = arguments['dob'];
      return MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          dob: DateTime.tryParse(dob ?? ''),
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
    case PostScreen.routeName:
      return MaterialPageRoute(
        builder: (context) => const PostScreen(),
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
