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
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    List desc = [];
    for (var data in description) {
      desc.add(data.text);
    }
    try {
      String compstr = await ref
          .read(imageRepositoryProvider)
          .cmprsSlctdFile(file.path, 'Audio');
      if (compstr == 'Failure') return 'Failure to upload post';
      String postId = 'aud_${const Uuid().v1()}';

      Contxtuser? usedata = ref.read(authRepositoryProvider).currentUserData;
      String audioUrl = usedata == null
          ? 'https://image-processor-storage.s3.us-west-2.amazonaws.com/images/3cf61c1011912a2173ea4dfa260f1108/halo-of-neon-ring-illuminated-in-the-stunning-landscape-of-yosemite.jpg'
          : usedata.profilePic;

      AdoPostModel post = AdoPostModel(
          adoPostUrl: audioUrl,
          adoPostId: postId,
          adoPostDesc: desc,
          postType: uploadtype,
          best: [],
          good: [],
          angry: [],
          reports: [],
          shares: [],
          uploadedTime: DateTime.now().toString(),
          comments: [],
          uplodrId: uid,
          adoData: compstr);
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
        .where((post) => post.reports.length <= 20)
        .toList();
  });
});
