import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/widgets/audio_widget.dart';
import 'package:contxt/widgets/video_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../../commonutilities.dart';

class CreatePetitionScreen extends ConsumerStatefulWidget {
  const CreatePetitionScreen({super.key});

  @override
  ConsumerState<CreatePetitionScreen> createState() =>
      _CreatePetitionScreenState();
}

class _CreatePetitionScreenState extends ConsumerState<CreatePetitionScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool isload = false;
  final _formKey = GlobalKey<FormState>();
  final List<MediaFile> _mediaFiles = [];
  String? _selectedPetitionType;
  String? _selectedMediaType;
  final List<String> _petitionTypes = [
    'Environmental Issues',
    'Social Justice',
    'Healthcare',
    'Education',
    'Animal Welfare',
    'Government Accountability',
    'Human Rights'
  ];
  final List<String> _mediaTypes = ['Photo', 'Audio', 'Video'];

  Future<void> _pickMedia() async {
    try {
      if (_selectedMediaType == 'Photo') {
        final pickedFile =
            await ImagePicker().pickImage(source: ImageSource.gallery);
        if (pickedFile != null) {
          setState(() {
            _mediaFiles.add(MediaFile(File(pickedFile.path), MediaType.photo));
          });
        }
      } else if (_selectedMediaType == 'Audio') {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.audio,
          allowMultiple: false,
        );

        if (result != null) {
          setState(() {
            _mediaFiles.add(
                MediaFile(File(result.files.single.path!), MediaType.audio));
          });
        }
      } else if (_selectedMediaType == 'Video') {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.video,
          allowMultiple: false,
        );

        if (result != null) {
          setState(() {
            _mediaFiles.add(
                MediaFile(File(result.files.single.path!), MediaType.video));
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking media: $e')),
        );
      }
    }
  }

  Future<void> _createPetition() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      isload = true;
    });

    String result = await ref
        .read(pplprespectiveRepositoryProvider)
        .createpetition(_mediaFiles, _titleController.text,
            _descriptionController.text, _selectedPetitionType!);

    if (result == 'Success' && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Petition created successfully!')),
      );
      setState(() {
        isload = false;
      });
      Navigator.pop(context);
    } // Go back after creating the petition
    else if (result.contains('Failure')) {
      setState(() {
        isload = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create petition: result ')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // title: const Text('Create Petition'),
        actions: [
          if (!isload)
            TextButton(
              onPressed: _createPetition,
              child: const Text(
                'Create Petition',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
            ),
          if (isload) const CircularProgressIndicator(),
          const SizedBox(
            width: 4,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.back1, AppColors.back2],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Title Field
                  TextFormField(
                    controller: _titleController,
                    decoration:
                        const InputDecoration(labelText: 'Petition Title'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      if (value.length > 100) {
                        return 'Title should be less than 100 charcters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Petition Type and Media Type Dropdowns

                  DropdownButtonFormField<String>(
                    initialValue: _selectedPetitionType,
                    hint: const Text(
                      'Select Petition Type',
                    ),
                    items: _petitionTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPetitionType = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a petition type';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedMediaType,
                    hint: const Text('Select Media Type'),
                    items: _mediaTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedMediaType = value;
                      });
                    },
                  ),

                  const SizedBox(height: 20),
                  if (!isload)
                    // Media Selection Button
                    ElevatedButton(
                      onPressed: _selectedMediaType != null ? _pickMedia : null,
                      child: const Text('Select Media'),
                    ),
                  const SizedBox(height: 20),

                  // Display Selected Media as Tabs
                  _mediaFiles.isNotEmpty
                      ? DefaultTabController(
                          length: _mediaFiles.length,
                          child: Column(
                            children: [
                              TabBar(
                                isScrollable: true,
                                tabs: _mediaFiles.map((file) {
                                  return Tab(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          file.file.path.split('/').last,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            setState(() {
                                              _mediaFiles.remove(file);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                              SizedBox(
                                height: 200, // Adjust height as needed
                                child: TabBarView(
                                  children: _mediaFiles.map((file) {
                                    if (file.type == MediaType.photo) {
                                      return Image.file(file.file);
                                    } else if (file.type == MediaType.audio) {
                                      return AudioPlayerWidget(
                                          audiofile: file.file);
                                    } else if (file.type == MediaType.video) {
                                      return VideoPlayerWidget(
                                          videoFile: file.file);
                                    } else {
                                      return Text(
                                          file.file.path.split('/').last);
                                    }
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(),

                  const SizedBox(height: 20),

                  // Description Field
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: null, // Allows for multiple lines
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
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

class MediaFile {
  final File file;
  final MediaType type;

  MediaFile(this.file, this.type);
}

enum MediaType { photo, audio, video }
