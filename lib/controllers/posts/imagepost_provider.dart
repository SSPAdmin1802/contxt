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
      String description, File file, String uploadtype, String uid) async {
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    try {
      String postId = 'img_${const Uuid().v1()}';
      final photoUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post/$uid/$postId', file);
      ImgPostModel post = ImgPostModel(
        imgPostUrl: photoUrl,
        imgPostId: postId,
        imgPostDesc: description,
        postType: uploadtype,
        likes: [],
        shares: [],
        uplodedTime: DateTime.now().millisecondsSinceEpoch.toString(),
        comments: [],
        uplodrId: uid,
      );
      firestore.collection('Post_Picture').doc(postId).set(post.toMap());
      res = await updateprofforpost(uid, postId);
      // res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }

  Future<String> updateprofforpost(String id, String postid) async {
    String res = 'some error occurred';
    try {
      await firestore.collection('contxtusers').doc(id).update({
        'posts': FieldValue.arrayUnion([postid])
      });
      res = "success";
    } catch (err) {
      res = 'Error updating profile ${err.toString()}';
    }
    return res;
  }

  Future<String> likeRdislikePost(dynamic post) async {
    String res = 'some error occurred';
    try {
      final user = auth.currentUser;
      if (user == null) {
        return 'Failure: Please try later';
      }
      if (post.likes.contains(user.uid)) {
        await firestore.collection('Post_Picture').doc(post.imgPostId).update({
          'likes': FieldValue.arrayRemove([auth.currentUser!.uid])
        });
      } else {
        await firestore.collection('Post_Picture').doc(post.imgPostId).update({
          'likes': FieldValue.arrayUnion([auth.currentUser!.uid])
        });
      }
      res = 'Success';
    } on FirebaseException catch (err) {
      res = 'Failure: ${err.message}';
    }
    return res;
  }

  Future<String> postComment(String collection, String postId, String text,
      String uid, String name, String profilePic) async {
    String res = "Some error occurred";
    try {
      if (text.isNotEmpty) {
        // if the likes list contains the user uid, we need to remove it
        String commentId = const Uuid().v1();
        firestore
            .collection(collection)
            .doc(postId)
            .collection('comments')
            .doc(commentId)
            .set({
          'usrPic': profilePic,
          'usrName': name,
          'usrId': uid,
          'comment': text,
          'commentId': commentId,
          'commentedOn': DateTime.now(),
          'likes': [],
          'dislikes': [],
          'reports': []
        });
        res = 'success';
      } else {
        res = "Please enter text";
      }
    } catch (err) {
      res = err.toString();
    }
    return res;
  }
}

final imagePostsProvider = StreamProvider<List<ImgPostModel>>((ref) {
  final firestore = ref.watch(imageRepositoryProvider).firestore;
  return firestore
      .collection('Post_Picture')
      .orderBy('uplodedTime', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return ImgPostModel.fromDocument(doc);
    }).toList();
  });
});
