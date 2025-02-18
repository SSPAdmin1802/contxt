import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CreatePollScreen extends ConsumerStatefulWidget {
  const CreatePollScreen({super.key});

  @override
  ConsumerState<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends ConsumerState<CreatePollScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _endDate;
  final List<PollItem> _pollItems = [];

  void _addPollItem(String description, List<String> options) {
    setState(() {
      _pollItems.add(PollItem(description: description, options: options));
    });
  }

  void _createPoll() async {
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      showSnackBar(
          context: context, content: "Title and Description is necessory");
      return;
    }
    if (_descriptionController.text.trim().length > 150) {
      showSnackBar(
          context: context,
          content: "Description should be less than 100 characters.");
      return;
    }
    if (_titleController.text.trim().length > 50) {
      showSnackBar(
          context: context,
          content: "Title should be less than 50 characters.");
      return;
    }
    final String res = await ref
        .read(pplprespectiveRepositoryProvider)
        .createPoll(_pollItems, _titleController.text,
            _descriptionController.text, _endDate);
    // Prepare the poll data

    if (res == 'Success') {
      if (mounted) {
        showSnackBar(context: context, content: 'Poll data added successfully');
        Navigator.pop(context);
      }
    } else if (res.contains('Failure')) {
      if (mounted) {
        showSnackBar(
            context: context,
            content: 'Failed to create poll, Please tr again later');
      }
    }
  }

  void _showAddPollItemDialog() {
    final TextEditingController itemDescController = TextEditingController();
    List<TextEditingController> optionControllers = [TextEditingController()];
    List<Widget> optionFields = [
      TextField(
        controller: optionControllers[0],
        decoration: const InputDecoration(labelText: 'Option'),
      ),
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Add Poll Item'),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        optionControllers.add(TextEditingController());
                        optionFields.add(
                          TextField(
                            controller: optionControllers.last,
                            decoration:
                                const InputDecoration(labelText: 'Option'),
                          ),
                        );
                      });
                    },
                    child: const Text('Add Option'),
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.9,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextField(
                        controller: itemDescController,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                      ),
                      const SizedBox(height: 16),
                      ...optionFields,
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          List<String> options = optionControllers
                              .map((controller) => controller.text)
                              .where((option) => option.isNotEmpty)
                              .toList();
                          if (itemDescController.text.isNotEmpty &&
                              options.isNotEmpty) {
                            _addPollItem(itemDescController.text, options);
                            Navigator.pop(context);
                          }
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Poll'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 184, 197, 200),
              Color(0xffFFFFFF),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('End Date: '),
                  TextButton(
                    onPressed: () async {
                      final selectedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (selectedDate != null) {
                        setState(() {
                          _endDate = selectedDate;
                        });
                      }
                    },
                    child: Text(
                      _endDate == null
                          ? 'Select End Date'
                          : DateFormat('yyyy-MM-dd').format(_endDate!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _showAddPollItemDialog,
                    child: const Text('Add Option'),
                  ),
                  ElevatedButton(
                    onPressed: _createPoll,
                    child: const Text('Create Poll'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                  child: ListView.builder(
                itemCount: _pollItems.length,
                itemBuilder: (context, index) {
                  return Dismissible(
                    key: Key(_pollItems[index].hashCode.toString()),
                    onDismissed: (direction) {
                      setState(() {
                        _pollItems.removeAt(index);
                      });
                    },
                    child: Card(
                      child: ListTile(
                        title: Text(_pollItems[index].description),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _pollItems[index]
                              .options
                              .map((option) => Text('- $option'))
                              .toList(),
                        ),
                      ),
                    ),
                  );
                },
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class PollItem {
  final String description;
  final List<String> options;

  PollItem({required this.description, required this.options});
}

class PollOptions {
  final String optDescription;
  final List<String> votes;

  PollOptions({required this.optDescription, required this.votes});
}
