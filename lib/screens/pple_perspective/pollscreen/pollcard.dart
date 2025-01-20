import 'package:contxt/commonutilities.dart';
import 'package:contxt/screens/pple_perspective/pplprspective_controllers/pplprespective_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PollCard extends ConsumerWidget {
  final String pollId;
  final dynamic doc;

  const PollCard({super.key, required this.doc, this.pollId = ''});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String description = doc['pollDesc'];
    List options = doc['options'];

    return Card(
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...options.map((option) {
              return ListTile(
                title: Text(option['option']),
                trailing: Text(option['votes'].length.toString()),
                onTap: () async {
                  final res = await ref
                      .read(pplprespectiveRepositoryProvider)
                      .pollVoting(option['option'], pollId, doc);

                  if (res && res == 'Failure' && context.mounted) {
                    showSnackBar(
                        context: context,
                        content: 'Something went wrong, try again later');
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
