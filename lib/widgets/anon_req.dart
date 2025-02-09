import 'package:flutter/material.dart';

class AnonChatDialog extends StatelessWidget {
  const AnonChatDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Anonymus Chats'),
      content: const Text('Would you like to chat Anonymusly?'),
      actions: [
        IconButton(
          icon: const Text('Close'),
          onPressed: () {
            Navigator.of(context).pop(null);
          },
        ),
        TextButton(
          child: const Text('No'),
          onPressed: () {
            Navigator.of(context).pop(false);
          },
        ),
        TextButton(
          child: const Text('Yes'),
          onPressed: () {
            Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
