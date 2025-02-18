import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/audio_post_model.dart';
import 'package:contxt/models/img_post_model.dart';
import 'package:contxt/models/video_post_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:video_compress/video_compress.dart';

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
      List description, File file, String uploadtype, String uid) async {
    // asking uid here because we dont want to make extra calls to firebase auth when we can just get from our state management
    String res = "Some error occurred";
    List desc = [];
    for (var data in description) {
      desc.add(data.text);
    }
    String compstr = await cmprsSlctdFile(file.path, 'Image');
    if (compstr == 'Failure') return 'Failure to upload post';

    File cmprsdFile = File(compstr);

    try {
      final userdata =
          await ref.read(authRepositoryProvider).getCurrentUserData();
      String postId = 'img_${const Uuid().v1()}';
      final photoUrl = await ref
          .read(authRepositoryProvider)
          .storeFileToFirebase('Post/$uid/$postId', cmprsdFile);
      ImgPostModel post = ImgPostModel(
        uplodrName: userdata!.usrName,
        imgPostUrl: photoUrl,
        imgPostId: postId,
        imgPostDesc: desc,
        postType: uploadtype,
        best: [],
        good: [],
        angry: [],
        shares: [],
        reports: [],
        uplodedTime: DateTime.now().toString(),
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

  Future<dynamic> getPostdetails(String postId, String coll) async {
    try {
      DocumentSnapshot doc = await firestore.collection(coll).doc(postId).get();
      if (doc.exists) {
        return coll == 'Post_Video'
            ? VdoPostModel.fromDocument(doc)
            : coll == 'Post_Picture'
                ? ImgPostModel.fromDocument(doc)
                : AdoPostModel.fromDocument(doc);
      } else {
        return ""; // Or handle the non-existence case differently
      }
    } catch (err) {
      return "";
    }
  }

  Future<String> cmprsSlctdFile(String filePath, String type) async {
    // Implement video compression logic here
    Future<String> imgComprs(String filePath) async {
      String path = 'Failure';
      final tempDir = Directory.systemTemp;
      final tempFile = '${tempDir.path}/compressed_image.jpg';

      await FlutterImageCompress.compressAndGetFile(
        filePath,
        tempFile,
        quality: 30,
      );

      path = tempFile;
      // }
      return path;
    }

    Future<String> vdoComprs(String filePath) async {
      try {
        final file = File(filePath);
        if (await file.exists()) {
          final compressedFile = await VideoCompress.compressVideo(filePath,
              quality: VideoQuality.MediumQuality);
          if (compressedFile != null) {
            return compressedFile.path!;
          }
        }
      } catch (err) {
        return err.toString();
      }
      return 'Failure';
    }

    // Method to convert audio file to binary string
    Future<String> audioFileToBinaryString(String filePath) async {
      final bytes = File(filePath).readAsBytesSync();
      return base64Encode(bytes); // Convert bytes to a base64 string
    }

    final compressedFile = type == "Video"
        ? vdoComprs(filePath)
        : type == "Image"
            ? imgComprs(filePath)
            : audioFileToBinaryString(filePath);
    return compressedFile;
  }

  // Method to convert binary string back to audio file
  Future<File> binaryStringToAudioFile(
      String binaryString, String outputPath) async {
    final bytes = base64Decode(binaryString); // Decode base64 string to bytes
    final file = File(outputPath);
    return file.writeAsBytes(bytes); // Write bytes to file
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

  Future<String> likeRdislikePost(dynamic post, String reaction,
      String collectionName, String postId) async {
    String res = 'some error occurred';
    try {
      final user = auth.currentUser;
      if (user == null) {
        return 'Failure: Please try later';
      }

      if ((post.best.contains(user.uid) && reaction == 'Best') ||
          (post.best.contains(user.uid) && reaction != 'Best')) {
        await firestore.collection(collectionName).doc(postId).update({
          'best': FieldValue.arrayRemove([auth.currentUser!.uid])
        });
      }
      if (!post.best.contains(user.uid) && reaction == 'Best') {
        await firestore.collection(collectionName).doc(postId).update({
          'best': FieldValue.arrayUnion([auth.currentUser!.uid])
        });
      }
      if ((post.good.contains(user.uid) && reaction == 'Good') ||
          (post.good.contains(user.uid) && reaction != 'Good')) {
        await firestore.collection(collectionName).doc(postId).update({
          'good': FieldValue.arrayRemove([auth.currentUser!.uid])
        });
      }
      if (!post.good.contains(user.uid) && reaction == 'Good') {
        await firestore.collection(collectionName).doc(postId).update({
          'good': FieldValue.arrayUnion([auth.currentUser!.uid])
        });
      }
      if ((post.angry.contains(user.uid) && reaction == 'Angry') ||
          (post.angry.contains(user.uid) && reaction != 'Angry')) {
        await firestore.collection(collectionName).doc(postId).update({
          'angry': FieldValue.arrayRemove([auth.currentUser!.uid])
        });
      }
      if (!post.angry.contains(user.uid) && reaction == 'Angry') {
        await firestore.collection(collectionName).doc(postId).update({
          'angry': FieldValue.arrayUnion([auth.currentUser!.uid])
        });
      }
      if ((post.reports.contains(user.uid) && reaction != 'Reports') ||
          (post.reports.contains(user.uid) && reaction == 'Reports')) {
        await firestore.collection(collectionName).doc(postId).update({
          'reports': FieldValue.arrayRemove([auth.currentUser!.uid])
        });
      }
      if (!post.reports.contains(user.uid) && reaction == 'Reports') {
        await firestore.collection(collectionName).doc(postId).update({
          'reports': FieldValue.arrayUnion([auth.currentUser!.uid])
        });
      }

      // if (reaction == 'Best') {
      //   if (post.best.contains(user.uid)) {
      //     await firestore
      //         .collection('Post_Picture')
      //         .doc(post.imgPostId)
      //         .update({
      //       'likes': FieldValue.arrayRemove([auth.currentUser!.uid])
      //     });
      //   } else {
      //     await firestore
      //         .collection('Post_Picture')
      //         .doc(post.imgPostId)
      //         .update({
      //       'likes': FieldValue.arrayUnion([auth.currentUser!.uid])
      //     });
      //   }
      // }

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
    // Client-side filtering:
    return snapshot.docs
        .map((doc) => ImgPostModel.fromDocument(doc))
        .where((post) => post.reports.length <= 20) // Filter here
        .toList();
  });
});
