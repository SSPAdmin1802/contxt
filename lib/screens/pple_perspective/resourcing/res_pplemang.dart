import 'package:contxt/controllers/pplprespective_controllers.dart';
import 'package:contxt/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupManagementScreen extends ConsumerStatefulWidget {
  final dynamic grpdet;
  final Contxtuser curusr;
  const GroupManagementScreen(
      {super.key, required this.grpdet, required this.curusr});

  @override
  ConsumerState<GroupManagementScreen> createState() =>
      _GroupManagementScreenState();
}

class _GroupManagementScreenState extends ConsumerState<GroupManagementScreen> {
  List<String> members = ["Alice", "Bob", "Charlie"];
  List<String> requests = ["David", "Eve"];

  @override
  Widget build(BuildContext context) {
    List members = widget.grpdet['members'];
    List requests = widget.grpdet['requests'];
    return Scaffold(
      appBar: AppBar(
        title: const Text("Group Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Members",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: members.length,
                itemBuilder: (context, index) {
                  final member = members[index];
                  return ListTile(
                    title: Text(member.split('__').last,
                        style: const TextStyle(fontSize: 20)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        String remRes = await ref
                            .read(pplprespectiveRepositoryProvider)
                            .remfrmGrp(
                                member, widget.grpdet['resoucingId'], context);
                        if (remRes == "Success") {
                          setState(() {
                            members.remove(member);
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 20),
            const Text("Pending Requests",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final request = requests[index];
                  return ListTile(
                    title: Text(request.split('__').last,
                        style: const TextStyle(fontSize: 20)),
                    trailing: TextButton(
                        // Use IconButton for consistency
                        child: const Text(
                          'Approve',
                          style: TextStyle(fontSize: 20),
                        ), // Approve icon
                        onPressed: () async {
                          String appres = await ref
                              .read(pplprespectiveRepositoryProvider)
                              .aprvGrpReq(request, widget.grpdet['resoucingId'],
                                  context);
                          if (appres == 'Success') {
                            setState(() {
                              members.add(request);
                              requests.remove(request);
                            });
                          }
                        } //_approveRequest(request),
                        ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
