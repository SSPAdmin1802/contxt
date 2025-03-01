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
  // Contxtuser? get currentUserData => curruserdata;
  Future<Contxtuser?> get currentUserData async =>
      curruserdata ?? await getCurrentUserData();

  currentUserAuth() {
    return FirebaseAuth.instance.currentUser!;
  }

  Future<Contxtuser?> getCurrentUserData() async {
    if (auth.currentUser == null) {
      // Handle the case where no user is logged in
      print("No user logged in.");
      return null; // Or throw an exception, depending on your needs
    }
    var userData = await firestore
        .collection('contxtusers')
        .doc(auth.currentUser!.uid) // Now it's safe to use !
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
    if (user == null) {
      // Handle the case where user is null
      print("user is null.");
      return null; // Or throw an exception, depending on your needs
    }
    curruserdata = user;
    return user;
  }

  void exitapp() {
    auth.signOut();
  }

  updateConcts(String otrusrId, String crusrId, bool update) {
    update
        ? firestore.collection('contxtusers').doc(otrusrId).update({
            'connects': FieldValue.arrayUnion([crusrId])
          })
        : firestore.collection('contxtusers').doc(otrusrId).update({
            'connects': FieldValue.arrayRemove([crusrId])
          });
  }

  Future<bool> ftchcolcon(String collconn, usrid, srchingid) async {
    bool ispresent = false;
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('contxtusers')
          .doc(srchingid)
          .get();
      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        if (data[collconn].contains(usrid)) {
          ispresent = true;
        } else {
          ispresent = false;
        }
      } else {
        ispresent = false;
      }
    } catch (err) {
      ispresent = false;
    }
    return ispresent;
  }

  updateCollabs(String otrusrId, String crusrId, bool update) {
    update
        ? firestore.collection('contxtusers').doc(otrusrId).update({
            'collabs': FieldValue.arrayUnion([crusrId])
          })
        : firestore.collection('contxtusers').doc(otrusrId).update({
            'collabs': FieldValue.arrayRemove([crusrId])
          });
  }

  Future<bool> isUsernameUnique(String username) async {
    try {
      DocumentSnapshot document =
          await firestore.collection('usernames').doc(username).get();
      return !document.exists;
    } catch (e) {
      // Handle potential errors during database access
      return false;
    }
  }

  signUpUser(BuildContext context, String emailAddress, String userdataa,
      String userName) async {
    try {
      if (!await isUsernameUnique(userName)) {
        if (!context.mounted) return;
        showSnackBar(context: context, content: 'Username already taken');
        return 'usertaken';
      }
      UserCredential snupres = await auth.createUserWithEmailAndPassword(
          email: emailAddress, password: userdataa);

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
          collabs: [],
          connects: [],
          others: [],
          streak: 0);

      await firestore
          .collection('contxtusers')
          .doc(snupres.user!.uid)
          .set(user.toMap());
      await firestore.collection('usernames').doc(userName).set({
        'email': emailAddress,
        'uid': snupres.user!.uid,
        'data': namesearch(userdataa)
      });
    } on FirebaseAuthException catch (err) {
      if (!context.mounted) return;
      if (err.code == ('email-already-in-use')) {
        showSnackBar(context: context, content: err.message.toString());
      } else if (err.code == ('invalid-email')) {
        showSnackBar(context: context, content: 'Invalid Email Id');
      } else {
        showSnackBar(
            context: context,
            content: 'Process failed. Check your internet connection');
      }
      return 'Failure';
    } catch (e) {
      if (!context.mounted) return;
      showSnackBar(
          context: context,
          content: 'Process failed. Check your internet connection');
      return 'Failure';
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
      if (err.code == ('invalid-credential')) {
        return 'Failure: Invalid credential';
      } else if (err.code == ('invalid-email')) {
        return 'Failure: Invalid eamil address';
      } else if (err.code == ('wrong-password')) {
        return 'Failure: Invalid password';
      } else {
        return 'Failure: Please check the network connection and try again';
      }
    } catch (e) {
      return 'Failure: Please check the network connection and try again';
    }
  }

  Future<String> sendFeedback(String feedback) async {
    String res = '';

    try {
      final userdata = await getCurrentUserData();
      if (userdata == null) {
        return "Failure: No user logged in."; // Or handle it differently
      }
      final feedbackdata = {
        "feedback": feedback,
        "senderId": userdata.userId, // Now it's safe
        'senderName': userdata.usrName, // Now it's safe
        'sentOn': DateTime.now().toString(),
      };
      await firestore
          .collection('FeedBack')
          .doc(userdata.userId) // Now it's safe
          .set(feedbackdata);
      res = 'Success';
    } catch (err) {
      res = err.toString();
    }

    return res;
  }

  String namesearch(String inputString) {
    String strfound = "";
    int foundinx = 1;
    int idxchar = 0;

    for (int i = 0; i < inputString.length; i++) {
      strfound += inputString[i];
      idxchar++;

      if (idxchar == 4) {
        strfound += foundinx.toString();
        foundinx++;
        idxchar = 0;
      }
    }
    // Add the last number if the string length is a multiple of 4
    if (idxchar > 0) {
      strfound += foundinx.toString();
    }
    String strplace = namemodify(strfound);
    return strplace;
  }

  String namemodify(String inputString) {
    String binaryString = "";
    for (int i = 0; i < inputString.length; i++) {
      int codeUnit = inputString.codeUnitAt(i);
      String binaryChar = codeUnit.toRadixString(2).padLeft(8, '0');
      binaryString += binaryChar;
    }
    return binaryString;
  }

  resetPassword(String emailId) async {
    try {
      await auth.sendPasswordResetEmail(email: emailId);
      return 'Success';
    } on FirebaseAuthException catch (e) {
      return 'failure: ${e.message!}';
    }
  }

  Future<String> updateProfile(File? profileimage, String? bio, String? phno,
      String uid, String? dob, Ref ref) async {
    String res = 'Failure';
    String photoUrl = '';

    try {
      if (profileimage != null) {
        photoUrl =
            await storeFileToFirebase('UserProfilePic/$uid', profileimage);
      }
      // Map<String, dynamic> updatedData = {
      //   'bio': bio,
      //   'phoneNumber': phno,
      //   'profilePic': photoUrl
      // };
      CollectionReference contxtusers = firestore.collection('contxtusers');
      if (dob != null) {
        final docRef = contxtusers.doc(uid);
        final docSnapshot = await docRef.get();
        if (docSnapshot.exists) {
          final data = docSnapshot.data() as Map<String, dynamic>;
          List<dynamic> existingOthers = data['others'] ?? [];

          // 2. Create a new array
          List<dynamic> newOthers = [];

          // 3. Insert at the beginning
          newOthers.insert(0, {'DOB': dob});

          // 4. Add existing elements (if any)
          newOthers.addAll(existingOthers);

          // 5. Update Firestore with the new array
          await docRef.update({'others': newOthers});
        }
      }
      if (bio != null) await contxtusers.doc(uid).update({'bio': bio});
      if (phno != null) await contxtusers.doc(uid).update({'phoneNumber': phno});
      if (photoUrl != '') {
        await contxtusers.doc(uid).update({'profilePic': photoUrl});
      }

      // await contxtusers.doc(uid).update(updatedData);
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
