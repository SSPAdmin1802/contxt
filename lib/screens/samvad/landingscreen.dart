import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/anam_provider/anam_chat_provider.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/samvad/samvad_provider.dart';
import 'package:contxt/screens/samvad/anamuser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SamvadListScreen extends ConsumerWidget {
  const SamvadListScreen({super.key});

  void enterAnam(WidgetRef ref, BuildContext context) async {
    final curruser = ref.watch(authRepositoryProvider).currentUser;
    if (curruser == null) {
      showSnackBar(context: context, content: 'curruser not found');
      return;
    }

    final String entrroom =
        await ref.read(anamRepositoryProvider).enterAnamque(curruser.uid);
    if (entrroom.contains('failure') && context.mounted) {
      showSnackBar(context: context, content: entrroom);
      return;
    }
    String connectiostate =
        await ref.read(anamRepositoryProvider).presentIn(curruser.uid);
    if (connectiostate.contains('failure') && context.mounted) {
      showSnackBar(context: context, content: connectiostate);
      // Navigator.pop(context);
      return;
    }
    List<String> connecData = connectiostate.split('###');
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Anamuser(
          userId: curruser.uid,
          chatPartnerId: connecData[0],
          chatId: connecData[1],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatListAsyncValue = ref.watch(chatListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Convos'),
      ),
      body: chatListAsyncValue.when(
        data: (chats) {
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              // final chat = chats[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundImage:
                        AssetImage('assets/images/sampleprof.jpeg'),
                  ),
                  title: const Text('UserName'),
                  subtitle: const Text('chat lastMessage'),
                  onTap: () {
                    // Navigate to chat screen (not implemented yet)
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // FloatingActionButton(
          //   onPressed: () {},
          //   tooltip: 'Local Chat',
          //   child: const Icon(Icons.chat),
          // ),
          // const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () async {
              enterAnam(ref, context);
            },
            tooltip: 'Web Chat',
            child: const Icon(Icons.web),
          ),
          // const SizedBox(height: 16),
          // FloatingActionButton(
          //   onPressed: () async {},
          //   tooltip: 'Poll',
          //   child: const Icon(Icons.list),
          // ),
        ],
      ),
    );
  }
}
