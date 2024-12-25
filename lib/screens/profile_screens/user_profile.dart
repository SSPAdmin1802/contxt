import 'dart:io';

import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/screens/profile_screens/edit_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/user-profile-screen';
  const UserProfileScreen({super.key, this.srchUser});
  final Contxtuser? srchUser;
  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  int _selectedIndex = 0;
  File? edtdprofimg;
  String? edtdBio;
  String? edtdName;
  String? edtdphno;

  final List<List<String>> _content = [
    ['Image 1', 'Image 2', 'Image 3', 'Image 4', 'Image 5', 'Image 6'],
    ['Video 1', 'Video 2', 'Video 3', 'Video 4', 'Video 5', 'Video 6'],
    ['Music 1', 'Music 2', 'Music 3', 'Music 4', 'Music 5', 'Music 6'],
    ['Poll 1', 'Poll 2', 'Poll 3', 'Poll 4', 'Poll 5', 'Poll 6'],
  ];

  getuserdata() {
    final user = ref.watch(authControllerProvider).getUserData();
    return user;
  }

  @override
  Widget build(BuildContext context) {
    //   var user =
    //       widget.srchUser ?? ref.watch(authControllerProvider).getUserData();
    //   if (user == null) {
    //   return const Center(child: CircularProgressIndicator());
    // }

    final size = MediaQuery.of(context).size;
    return FutureBuilder<Contxtuser?>(
        future: widget.srchUser != null
            ? Future.value(widget.srchUser)
            : ref.watch(authControllerProvider).getUserData(),
        builder: (context, usersnap) {
          if (usersnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (usersnap.hasError) {
            return Center(child: Text('Error: ${usersnap.error}'));
          } else if (!usersnap.hasData || usersnap.data == null) {
            return const Center(child: Text('User  not found'));
          }

          final user = usersnap.data!;
          // print('user: $user');
          return Scaffold(
            appBar: AppBar(
              title: const Text('User profile'),
              actions: [
                IconButton(
                  onPressed: () => {ref.read(authRepositoryProvider).exitapp()},
                  icon: const Icon(Icons.logout),
                ),
                IconButton(
                  onPressed: () async {
                    final edtdval = await Navigator.pushNamed(
                        context, EditProfileScreen.routeName,
                        arguments: {
                          'name': user.usrName,
                          'uid': user.userId,
                          'bio': user.bio,
                          'profilePic': user.profilePic,
                          'phno': user.phoneNumber,
                        });
                    if (edtdval != null && edtdval is Map) {
                      setState(() {
                        edtdName = edtdval['username'] ??
                            ''; // Assuming 'username' is returned
                        edtdBio =
                            edtdval['bio'] ?? ''; // Assuming 'bio' is returned
                        edtdphno = edtdval['phonenumber'] ??
                            ''; // Assuming 'phonenumber' is returned
                        edtdprofimg = edtdval[
                            'profimg']; // Assuming 'profimg' is returned
                      });
                    }
                  },
                  icon: const Icon(Icons.edit),
                )
              ],
            ),
            body: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _rankStreak('Rank', user.rank.toString()),
                            const SizedBox(height: 40),
                            _rankStreak('Streak', user.streak.toString()),
                            const SizedBox(height: 40),
                            _rankStreak('Posts', user.posts.length.toString()),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: size.width * 0.6,
                      height: size.height * 0.4,
                      margin: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8.0,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.58,
                            height: MediaQuery.of(context).size.width * 0.78,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              image: DecorationImage(
                                image: user.profilePic.isNotEmpty
                                    ? NetworkImage(user.profilePic)
                                    : edtdprofimg != null
                                        ? FileImage(edtdprofimg!)
                                        : const AssetImage(
                                            'assets/images/sampleprof.jpeg'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            child: Container(
                              color: Colors.white.withOpacity(0.7),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: Text(
                                edtdName != null ? edtdName! : user.usrName,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Text(
                        edtdBio != null ? edtdBio! : user.bio,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildButton('Images', 0),
                    _buildButton('Videos', 1),
                    _buildButton('Music', 2),
                    _buildButton(' Polls', 3),
                  ],
                ),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1,
                    ),
                    itemCount: _content[_selectedIndex].length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: Center(
                          child: Text(_content[_selectedIndex][index]),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        });
  }

  Widget _buildButton(String title, int index) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Text(title),
    );
  }

  Widget _rankStreak(String title, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontSize: 16)),
        Text(value, style: const TextStyle(fontSize: 20)),
      ],
    );
  }
}
