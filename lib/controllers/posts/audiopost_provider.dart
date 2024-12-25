import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/audio_post_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final audioRepositoryProvider = Provider((ref) => VideoRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
    ref: ref));

class VideoRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  VideoRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  Future<String> uploadAdoPost(
      String description, File file, String uploadtype, String uid) async {
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    try {
      String postId = 'aud_${const Uuid().v1()}';
      final audioUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post/$uid/$postId', file);
      AdoPostModel post = AdoPostModel(
        adoPostUrl: audioUrl,
        adoPostId: 'aud_$postId',
        adoPostDesc: description,
        postType: uploadtype,
        likes: [],
        shares: [],
        uploadedTime: DateTime.now().millisecondsSinceEpoch.toString(),
        comments: [],
        uplodrId: uid,
      );
      firestore.collection('Post_Audio').doc(postId).set(post.toMap());
      res = await ref
          .read(imageRepositoryProvider)
          .updateprofforpost(uid, postId);
      // res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }
}

final audioFilesProvider = StreamProvider<List<AdoPostModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('Post_Audio')
      .orderBy('uploadedTime', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => AdoPostModel.fromMap(doc.data()))
        .toList();
  });
});
