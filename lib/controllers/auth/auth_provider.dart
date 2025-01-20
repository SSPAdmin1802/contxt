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

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  AuthRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage});

  User? currUsr;

  setCurUser() {
    currUsr = auth.currentUser;
  }

  User? get currentUser => currUsr;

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

  void signInUser(
    BuildContext context,
    String emailAddress,
    String password,
  ) async {
    try {
      await auth.signInWithEmailAndPassword(
          email: emailAddress, password: password);
    } on FirebaseAuthException catch (err) {
      if (!context.mounted) return;
      showSnackBar(context: context, content: err.message!);
    } catch (e) {
      if (!context.mounted) return;
      showSnackBar(context: context, content: e.toString());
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
}
