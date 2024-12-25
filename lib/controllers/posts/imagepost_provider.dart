import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/img_post_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final imageRepositoryProvider = Provider((ref) => ImageRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
    ref: ref));

class ImageRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  ImageRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  Future<String> uploadPicPost(
      String description, File file, String uid) async {
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    try {
      String postId = const Uuid().v1();
      final photoUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post_Picture/$uid/$postId', file);
      ImgPostModel post = ImgPostModel(
        imgPostUrl: photoUrl,
        imgPostId: postId,
        imgPostDesc: description,
        likes: [],
        shares: [],
        uplodedTime: DateTime.now().millisecondsSinceEpoch.toString(),
        comments: [],
        uplodrId: uid,
      );
      firestore.collection('Post_Picture').doc(postId).set(post.toMap());
      res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }
}

final imagePostsProvider = StreamProvider<List<ImgPostModel>>((ref) {
  final firestore = ref.watch(imageRepositoryProvider).firestore;
  return firestore.collection('Post_Picture').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) {
      return ImgPostModel.fromDocument(doc);
    }).toList();
  });
});
