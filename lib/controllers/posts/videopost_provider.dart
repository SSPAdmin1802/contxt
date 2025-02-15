import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/controllers/posts/imagepost_provider.dart';
import 'package:contxt/models/video_post_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final videoRepositoryProvider = Provider((ref) => VideoRepository(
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

  Future<String> uploadVdoPost(
      List description, File file, String uploadtype, String uid) async {
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    List desc = [];
    for (var data in description) {
      desc.add(data.text);
    }
    try {
      // String compstr = await ref
      //     .read(imageRepositoryProvider)
      //     .cmprsSlctdFile(file.path, 'Video');
      // if (compstr == 'Failure') return 'Failure to upload post';

      // File cmprsdFile = File(compstr);
      String postId = 'vid_${const Uuid().v1()}';
      final videoUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post/$uid/$postId', file);
      VdoPostModel post = VdoPostModel(
        vdoPostUrl: videoUrl,
        vdoPostId: postId,
        vdoPostDesc: desc,
        postType: uploadtype,
        best: [],
        good: [],
        angry: [],
        reports: [],
        shares: [],
        uploadedTime: DateTime.now().toString(),
        comments: [],
        uplodrId: uid,
      );
      firestore.collection('Post_Video').doc(postId).set(post.toMap());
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

final videoPostsProvider = StreamProvider<List<VdoPostModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('Post_Video')
      .orderBy('uploadedTime', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => VdoPostModel.fromMap(doc.data()))
        .where((post) => post.reports.length <= 20)
        .toList();
  });
});
