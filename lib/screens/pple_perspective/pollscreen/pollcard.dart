import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PollCard extends ConsumerWidget {
  final Map<String, dynamic> polldata;
  final Contxtuser userdata;
  final String pollId;
  final dynamic doc;

  const PollCard(
      {super.key,
      required this.doc,
      this.pollId = '',
      required this.userdata,
      required this.polldata});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String description = doc['pollDesc'];
    List options = doc['options'];

    return Card(
      color: AppColors.lightGray,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...options.map((option) {
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(20.0), // Adjust radius as needed
                ),
                tileColor: option['votes'].contains(userdata.userId)
                    ? AppColors.teeal
                    : AppColors.lightGray,
                title: Text(option['option']),
                trailing: Text(option['votes'].length.toString()),
                onTap: () async {
                  if (polldata['status'] != 'Active') return;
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
