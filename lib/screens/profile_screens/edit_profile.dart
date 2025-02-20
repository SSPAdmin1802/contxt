import 'dart:io';

import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/edit-profile-screen';
  const EditProfileScreen({
    super.key,
    required this.name,
    required this.uid,
    required this.bio,
    required this.profilePic,
    required this.phno,
  });
  final String name;
  final String uid;
  final String bio;
  final String profilePic;
  final String phno;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isloading = false;
  String username = '';
  String bio = '';
  String phoneNumber = '';
  File? profimg; // Placeholder URL

  void _pickImage(BuildContext context) async {
    File? imageFile = await selectImage(context);
    if (imageFile != null) {
      // Do something with the selected image file
      setState(() {
        profimg = imageFile;
      });
    } else {
      if (!context.mounted) return;
      showSnackBar(context: context, content: "Image not selected");
    }
  }

  void produpdate(BuildContext context, proimg, usrname, bioo, phno) async {
    setState(() {
      isloading = true;
    });
    Contxtuser? user = await ref.read(authControllerProvider).getUserData();
    if (user == null) {
      setState(() {
        isloading = false;
      });
      if (!context.mounted) {
        return;
      }
      showSnackBar(context: context, content: "Something went wrong");
      Navigator.pop(context, null);
    }
    String updres = await ref.read(authControllerProvider).updateProfile(
          proimg,
          // usrname,
          bioo,
          phno,
          user!.userId,
        );
    if (updres == 'Success') {
      if (!context.mounted) {
        return;
      }
      final edtdusr = {
        // 'username': usrname,
        'bio': bioo,
        'phonenumber': phno,
        'profimg': proimg,
      };
      setState(() {
        isloading = false;
      });
      showSnackBar(context: context, content: "Profile Updated");

      Navigator.pop(context, edtdusr);
    } else {
      setState(() {
        isloading = false;
      });
      if (!context.mounted) return;
      showSnackBar(context: context, content: updres);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        colors: [
          AppColors.back1,
          AppColors.back2,
        ],
        title: Text('Edit Profile'),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        //  width: MediaQuery.of(context).size.height,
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Picture Section
                  Center(
                    child: Column(
                      children: [
                        if (profimg == null)
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: widget.profilePic != ''
                                ? NetworkImage(widget.profilePic)
                                : const AssetImage(
                                    'assets/images/sampleprof.jpeg'),
                          ),
                        if (profimg != null)
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: FileImage(
                                profimg!), // Use FileImage instead of Image.file
                          ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            // Logic to change profile picture
                            _pickImage(context);
                          },
                          child: const Text('Change Picture'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Username Field
                  // TextFormField(
                  //   decoration: const InputDecoration(
                  //     labelText: 'Username',
                  //     border: OutlineInputBorder(),
                  //   ),
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return 'Please enter your username';
                  //     }
                  //     return null;
                  //   },
                  //   onChanged: (value) {
                  //     setState(() {
                  //       username = value;
                  //     });
                  //   },
                  // ),
                  // const SizedBox(height: 20),

                  // Bio Field
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    maxLength: 150,
                    onChanged: (value) {
                      setState(() {
                        bio = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Phone Number Field
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value != null && value.length < 10) {
                        return 'Please enter proper phone number';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        phoneNumber = value.toString();
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // Logic to save changes
                            produpdate(
                                context, profimg, username, bio, phoneNumber);
                          }
                        },
                        child: isloading
                            ? const CircularProgressIndicator()
                            : const Text('Save Changes'),
                      ),
                      // if (!isloading)
                      //   TextButton(
                      //     onPressed: () {
                      //       // Logic to cancel changes
                      //       Navigator.pop(context);
                      //     },
                      //     child: const Text('Cancel'),
                      //   ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
