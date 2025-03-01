import 'package:contxt/commonutilities.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchUsersDialog extends StatefulWidget {
  const SearchUsersDialog({super.key});

  @override
  State<SearchUsersDialog> createState() => _SearchUsersDialogState();
}

class _SearchUsersDialogState extends State<SearchUsersDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<DocumentSnapshot> _users = [];
  List<DocumentSnapshot> _filteredUsers = [];
  bool _isLoading = false;

  // Fetch users from Firestore
  Future<void> _fetchUsers(String query) async {
    setState(() {
      _isLoading = true;
    });

    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('contxtusers')
          .where('usrName', isGreaterThanOrEqualTo: query)
          .where('usrName', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      setState(() {
        _users = querySnapshot.docs;
        // _filteredUsers = _users; // Initialize filtered users
        final currentUserId = FirebaseAuth.instance.currentUser?.uid;
        _filteredUsers = currentUserId != null
            ? _users.where((user) => user.id != currentUserId).toList()
            : _users;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      showSnackBar(
          context: context,
          content: 'Failed to fetch details, try again later');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Return selected user data
  void _returnSelectedUser(DocumentSnapshot user) {
    Navigator.of(context).pop(user); // Return the selected user data
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Text('Search Users'),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      content: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        width: MediaQuery.of(context).size.width * 0.9,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Type a username...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    _fetchUsers(_searchController
                        .text); // Fetch users on search icon click
                  },
                ),
              ),
              onChanged: (value) {
                _fetchUsers(value); // Fetch users on text change
              },
            ),
            const SizedBox(height: 10),
            _isLoading
                ? const CircularProgressIndicator()
                : Expanded(
                    child: ListView.builder(
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: user['profilePic'] != ''
                                ? NetworkImage(user['profilePic'])
                                : const AssetImage(
                                    'assets/images/sampleprof.jpeg'),
                          ),
                          title: Text(user['usrName'] ?? ''),

                          onTap: () =>
                              _returnSelectedUser(user), // Return user on tap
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
