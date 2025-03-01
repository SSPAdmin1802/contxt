import 'dart:io';

import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_controller.dart';
import 'package:contxt/models/user_model.dart';
import 'package:contxt/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  static const routeName = '/edit-profile-screen';
  const EditProfileScreen(
      {super.key,
      required this.name,
      required this.uid,
      required this.profilePic,
      this.bio,
      this.phno,
      this.dob});
  final String name;
  final String uid;
  final String? bio;
  final String profilePic;
  final String? phno;
  final DateTime? dob;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String oldbio = '';
  DateTime? olddob;
  String oldphno = '';
  bool isloading = false;
  // String username = '';
  // String bio = '';
  // String phoneNumber = '';
  File? profimg;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _phnoController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.dob;
    if (_selectedDate != null) {
      setState(() {
        _dateController.text = _formatDate(_selectedDate!);
      });
    }
    setState(() {
      _bioController.text = widget.bio ?? '';
      oldbio = widget.bio ?? '';
      _phnoController.text = widget.phno ?? '';
      oldphno = widget.phno ?? '';
      olddob = widget.dob;
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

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

  void produpdate(BuildContext context, proimg, dob, bioo, phno) async {
    setState(() {
      isloading = true;
    });
    if (dob != null && dob == olddob) {
      dob = null;
    }
    if (bioo != null && bioo == oldbio) {
      bioo = null;
    }
    if (phno != null && phno == oldphno) {
      phno = null;
    }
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
          dob,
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 100, now.month, now.day),
      lastDate: DateTime(now.year - 10, now.month, now.day),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  void _showSimpleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Information'),
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    'Date of Birth is necessory for Content Moderation',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  Text(
                    'Phone number is necessory for two factor authentication',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: const Text('Close'),
            ),
            // Add more SimpleDialogOptions or other widgets here if needed
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        colors: const [
          AppColors.back1,
          AppColors.back2,
        ],
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
              onPressed: () {
                _showSimpleDialog(context);
              },
              icon: const Icon(Icons.info)),
        ],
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

                  InkWell(
                    onTap: () => _selectDate(context),
                    child: IgnorePointer(
                      child: TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth',
                          hintText: 'Select your date of birth',
                          prefixIcon: Icon(Icons.calendar_today),
                          // suffix: IconButton(
                          //     onPressed: () {
                          //       _showSimpleDialog(context, 'dob');
                          //     },
                          //     icon: const Icon(Icons.info)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select your date of birth';
                          }
                          return null;
                        },
                      ),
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
                    controller: _bioController,
                    decoration: const InputDecoration(
                      // labelText: 'Bio',
                      hintText: 'Bio',
                      // border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.wrap_text_outlined),
                    ),
                    maxLines: 2,
                    maxLength: 250,
                    onChanged: (value) {
                      // setState(() {
                      //   bio = value;
                      // });
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _phnoController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      // labelText: 'Phone Number',
                      hintText: 'Enter your phone number',
                      prefixIcon: Icon(Icons.phone),
                      // suffix: IconButton(
                      //     onPressed: () {
                      //       _showSimpleDialog(context, 'phNumber');
                      //     },
                      //     icon: const Icon(Icons.info)),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter
                          .digitsOnly, // Allow only digits
                      LengthLimitingTextInputFormatter(
                          15), // Limit the length to 15
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }

                      if (value.length < 10) {
                        return 'Phone number must be at least 10 digits';
                      }

                      return null;
                    },
                    // onChanged: (value) {
                    //   setState(() {
                    //     phoneNumber = _phnoController.text.toString();
                    //   });
                    // },
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  // Phone Number Field
                  // TextFormField(
                  //   controller: _phnoController,
                  //   decoration: const InputDecoration(
                  //     labelText: 'Phone Number',
                  //     border: OutlineInputBorder(),
                  //   ),
                  //   inputFormatters: [
                  //     FilteringTextInputFormatter
                  //         .digitsOnly, // Allow only digits
                  //     LengthLimitingTextInputFormatter(
                  //         15), // Limit the length to 15
                  //   ],
                  //   keyboardType: TextInputType.phone,
                  //   validator: (value) {
                  //     if (value == null || value.isEmpty) {
                  //       return 'Please enter your phone number';
                  //     }

                  //     // Remove any non-digit characters (e.g., spaces, dashes)
                  //     final cleanedValue =
                  //         value.replaceAll(RegExp(r'[^0-9]'), '');

                  //     if (cleanedValue.length < 10) {
                  //       return 'Phone number must be at least 10 digits';
                  //     }

                  //     // Check if the cleaned value contains only digits
                  //     if (!RegExp(r'^[0-9]+$').hasMatch(cleanedValue)) {
                  //       return 'Phone number must contain only numbers';
                  //     }

                  //     // If all checks pass, return null (no error)
                  //     return null;
                  //   },
                  //   onChanged: (value) {
                  //     setState(() {
                  //       phoneNumber = value.toString();
                  //     });
                  //   },
                  // ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      isloading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  // Logic to save changes
                                  produpdate(
                                      context,
                                      profimg,
                                      DateFormat('yyyy-MM-dd')
                                          .format(_selectedDate!),
                                      _bioController.text,
                                      _phnoController.text.toString());
                                }
                              },
                              child: const Text('Save Changes'),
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
