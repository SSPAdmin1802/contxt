import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/models/user_model.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    firebaseStorage: FirebaseStorage.instance,
  ),
);

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  AuthRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage});

  User? currUsr;
  Contxtuser? curruserdata;

  setCurUser() {
    currUsr = auth.currentUser;
    getCurrentUserData();
  }

  User? get currentUser => currUsr;
  Contxtuser? get currentUserData => curruserdata;

  currentUserAuth() {
    return FirebaseAuth.instance.currentUser!;
  }

  Future<Contxtuser?> getCurrentUserData() async {
    var userData = await firestore
        .collection('contxtusers')
        .doc(auth.currentUser?.uid)
        .get();
    Contxtuser? user;
    if (userData.data() != null) {
      user = Contxtuser.fromMap(userData.data()!);
    }
    curruserdata = user;
    return user;
  }

  Future<Contxtuser?> getotherUserData(String userId) async {
    var userData = await firestore.collection('contxtusers').doc(userId).get();
    Contxtuser? user;
    if (userData.data() != null) {
      user = Contxtuser.fromMap(userData.data()!);
    }
    curruserdata = user;
    return user;
  }

  void exitapp() {
    auth.signOut();
  }

  void signUpUser(BuildContext context, String emailAddress, String password,
      String userName) async {
    try {
      UserCredential snupres = await auth.createUserWithEmailAndPassword(
          email: emailAddress, password: password);

      Contxtuser user = Contxtuser(
          emailId: emailAddress,
          // password: password
          userId: snupres.user!.uid,
          usrName: userName,
          profilePic: '',
          posts: [],
          phoneNumber: '',
          rank: 0,
          bio: '',
          streak: 0);

      await firestore
          .collection('contxtusers')
          .doc(snupres.user!.uid)
          .set(user.toMap());
    } on FirebaseAuthException catch (err) {
      if (!context.mounted) return;
      showSnackBar(context: context, content: err.message!);
    } catch (e) {
      if (!context.mounted) return;
      showSnackBar(context: context, content: e.toString());
    }
  }

  signInUser(
    String emailAddress,
    String password,
  ) async {
    try {
      await auth.signInWithEmailAndPassword(
          email: emailAddress, password: password);
      return "Success";
    } on FirebaseAuthException catch (err) {
      return 'Failure: ${err.message} ';
    } catch (e) {
      return 'Failure: ${e.toString()} ';
    }
  }

  Future<String> sendFeedback(String feedback) async {
    String res = '';
    if (currentUser == null) {
      final userdata = await getCurrentUserData();
      try {
        final feedbackdata = {
          "feedback": feedback,
          "senderId": userdata!.userId,
          'senderName': userdata.usrName,
          'sentOn': DateTime.now().toString(),
        };
        await firestore
            .collection('FeedBack')
            .doc(userdata.userId)
            .set(feedbackdata);
        res = 'Success';
      } catch (err) {
        res = err.toString();
      }
    }
    return res;
  }

  resetPassword(String emailId) async {
    try {
      await auth.sendPasswordResetEmail(email: emailId);
      return 'Success';
    } on FirebaseAuthException catch (e) {
      return 'failure: ${e.message!}';
    }
  }

  Future<String> updateProfile(File? profileimage, String username, String bio,
      String phno, String uid, Ref ref) async {
    String res = 'Failure';
    String photoUrl = '';

    try {
      if (profileimage != null) {
        photoUrl =
            await storeFileToFirebase('UserProfilePic/$uid', profileimage);
      }
      Map<String, dynamic> updatedData = {
        'usrName': username,
        'bio': bio,
        'phoneNumber': phno,
        'profilePic': photoUrl
      };
      CollectionReference contxtusers = firestore.collection('contxtusers');
      await contxtusers.doc(uid).update(updatedData);
      res = 'Success';
    } on FirebaseAuthException catch (err) {
      res = err.message.toString();
    } catch (e) {
      return e.toString();
    }
    return res;
  }

  Future<String> storeFileToFirebase(String ref, File file) async {
    UploadTask uploadTask = firebaseStorage.ref().child(ref).putFile(file);
    TaskSnapshot snap = await uploadTask;
    String downloadUrl = await snap.ref.getDownloadURL();
    return downloadUrl;
  }

  Future<List<Contxtuser>> fetchUsers(
      {String? searchQuery, int limit = 10, Contxtuser? lastUser}) async {
    Query query =
        firestore.collection('contxtusers').orderBy('usrName').limit(limit);

    // Apply search query if provided
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query
          .where('usrName', isGreaterThanOrEqualTo: searchQuery)
          .where('usrName', isLessThanOrEqualTo: '$searchQuery\uf8ff');
    }

    // Apply pagination
    if (lastUser != null) {
      query = query.startAfter([lastUser.usrName]);
    }

    QuerySnapshot snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Contxtuser.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }
}
