import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/audio_post_model.dart';
import 'package:contxt/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../auth/auth_provider.dart';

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
      List description, File file, String uploadtype, String uid) async {
    String res = "Some error occurred";
    List desc = [];
    for (var data in description) {
      desc.add(data.text);
    }
    try {
      String newPostId = 'aud_${const Uuid().v1()}';

      final newAdopostUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post/$uid/$newPostId', file);

      Contxtuser? currentUserData = await ref.read(authRepositoryProvider).currentUserData;
      if (currentUserData == null) {
          return 'User data is not available';
      }

      String audoimgUrl = currentUserData == null
          ? 'https://image-processor-storage.s3.us-west-2.amazonaws.com/images/3cf61c1011912a2173ea4dfa260f1108/halo-of-neon-ring-illuminated-in-the-stunning-landscape-of-yosemite.jpg'
          : currentUserData.profilePic;

      AdoPostModel post = AdoPostModel(
          adoImgUrl: audoimgUrl,
          adoPostId: newPostId,
          adoPostDesc: desc,
          postType: uploadtype,
          adoPostUrl: newAdopostUrl,
          best: [],
          good: [],
          angry: [],
          reports: [],
          shares: [],
          uploadedTime: DateTime.now().toString(),
          comments: [],
          uplodrId: uid,
          adoData: '');
      firestore.collection('Post_Audio').doc(newPostId).set(post.toMap());
      res = await ref
          .read(imageRepositoryProvider)
          .updateprofforpost(uid, newPostId);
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
        .where((post) => post.reports.length <= 20)
        .toList();
  });
});
