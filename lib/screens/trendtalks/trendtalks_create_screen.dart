import 'dart:io';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/trendtalks/trendtalk_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateTTScreen extends ConsumerStatefulWidget {
  const CreateTTScreen({super.key});

  @override
  ConsumerState<CreateTTScreen> createState() => _CreateTTScreenState();
}

class _CreateTTScreenState extends ConsumerState<CreateTTScreen> {
  final TextEditingController _ttNameController = TextEditingController();
  final TextEditingController _ttDescController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  File? ttProfpic;
  bool isprivate = false;
  bool isloading = false;

  void _pickImage(BuildContext context) async {
    File? imageFile = await selectImage(context);
    if (imageFile != null) {
      setState(() {
        ttProfpic = imageFile;
      });
    } else {
      if (!context.mounted) return;
      showSnackBar(context: context, content: "Image not selected");
    }
  }

  void _createTT(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isloading = true;
      });
      final curuser = ref.watch(authRepositoryProvider).currentUser;
      if (curuser == null) return;
      final String ttcrtres = await ref
          .read(trendtalksRepositoryProvider)
          .createTT(_ttNameController.text, ttProfpic, _ttDescController.text,
              isprivate, curuser.uid);
      if (ttcrtres == 'success') {
        setState(() {
          isloading = false;
        });
        if (context.mounted) {
          showSnackBar(
              context: context, content: "TrendTalk created successfully");
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create TT'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: ttProfpic != null
                    ? FileImage(ttProfpic!)
                    : const AssetImage('assets/images/sampleprof.jpeg'),
              ),
              const SizedBox(height: 10),
              if (!isloading)
                ElevatedButton(
                  onPressed: () {
                    _pickImage(context);
                  },
                  child: const Text('Select Image'),
                ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _ttNameController,
                decoration: const InputDecoration(labelText: 'Enter TT name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter TT name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _ttDescController,
                decoration:
                    const InputDecoration(labelText: 'Enter TT description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter TT description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: SwitchListTile(
                      title: const Text('Private TT'),
                      value: isprivate,
                      onChanged: (value) {
                        setState(() {
                          isprivate = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  if(!isloading) // Add some spacing if needed
                  ElevatedButton(
                    onPressed: () {
                      _createTT(context);
                    },
                    child: const Text('Create Group'),
                  ),
                  if(isloading)
                  const CircularProgressIndicator(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
