import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contxt/commonutilities.dart';
import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/petitions_models.dart';
import 'package:contxt/models/pollmodel.dart';
import 'package:contxt/models/ppleresourcingmodel.dart';
import 'package:contxt/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

final pplprespectiveRepositoryProvider = Provider(
  (ref) => PplprespectiveRepository(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      firebaseStorage: FirebaseStorage.instance,
      ref: ref),
);

class PplprespectiveRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;
  final Ref ref;
  PplprespectiveRepository(
      {required this.auth,
      required this.firestore,
      required this.firebaseStorage,
      required this.ref});

  Future<String> createpetition(mediaFiles, title, desc, petTpe) async {
    String res = '';
    try {
      // Upload media to Firebase Storage
      List<String> mediaUrls = [];
      final petid = const Uuid().v1();
      for (var file in mediaFiles) {
        final mimeType = lookupMimeType(file.file.path);
        final fileName = file.file.path.split('/').last;
        final storageRef = FirebaseStorage.instance.ref().child(
            'petition_media/$petid/${fileName}_$mimeType${const Uuid().v1()}');
        await storageRef.putFile(file.file);
        mediaUrls.add(await storageRef.getDownloadURL());
      }

      PetitionModel petition = PetitionModel(
        petitionId: petid,
        title: title,
        createdBy: auth.currentUser!.uid,
        createdon: DateTime.now(),
        description: desc,
        petitionType: petTpe,
        mediaUrls: mediaUrls,
        status: 'Active',
        signatures: [],
        disagrees: [],
      );

      // Save petition to Firestore
      await FirebaseFirestore.instance
          .collection('petitions')
          .add(petition.toMap());
      // Go back after creating the petition
      res = 'Success';
    } catch (e) {
      res = 'Failure ${e.toString()}';
    }
    return res;
  }

  Future<String> delPetition(petid) async {
    String res = '';
    try {
      await FirebaseFirestore.instance
          .collection('petitions')
          .doc(petid)
          .delete();
      res = 'Success';
    } catch (err) {
      res = 'Failure ${err.toString()}';
    }
    return res;
  }

  Future<String> petSignorunsign(
      String petid, String type, bool exist, userId) async {
    String res = '';
    try {
      if (type == 'Sign') {
        await FirebaseFirestore.instance
            .collection('petitions')
            .doc(petid)
            .update({
          'signatures': FieldValue.arrayUnion(
              [userId]), // Add userId to the signatures array
        });
        if (exist) {
          await FirebaseFirestore.instance
              .collection('petitions')
              .doc(petid)
              .update({
            'disagrees': FieldValue.arrayRemove(
                [userId]), // Add userId to the signatures array
          });
        }
        res = 'Success';
      } else if (type == 'unsign') {
        await FirebaseFirestore.instance
            .collection('petitions')
            .doc(petid)
            .update({
          'disagrees': FieldValue.arrayUnion(
              [userId]), // Add userId to the signatures array
        });
        if (exist) {
          await FirebaseFirestore.instance
              .collection('petitions')
              .doc(petid)
              .update({
            'signatures': FieldValue.arrayRemove(
                [userId]), // Add userId to the signatures array
          });
        }
        res = 'Success';
      }
    } catch (err) {
      res = 'Failure ${err.toString()}';
    }
    return res;
  }

  Future<String> createPoll(pollItems, title, desc, enddate) async {
    Contxtuser? curuser = ref.read(authRepositoryProvider).curruserdata;
    if (curuser == null) {
      return 'Failure: failed to connect to server please try later';
    }
    String res = '';
    try {
      final List<dynamic> polldata = pollItems.map((item) {
        return {
          'pollDesc': item.description,
          'pollId': const Uuid().v1(),
          'options': item.options.map((option) {
            return {
              'option': option,
              'votes': [] // Initialize votes as an empty list
            };
          }).toList(),
          'imageUrl': ''
        };
      }).toList();

      // Create the main poll document
      final poll = PollingModel(
          id: const Uuid().v4(),
          createdBy: auth.currentUser!.uid,
          title: title,
          desc: desc,
          createdDate: DateTime.now().toString(),
          endDate: enddate.toString(),
          status: 'Active',
          creatorName: curuser.usrName);

      // Add the main poll document to Firestore
      FirebaseFirestore.instance
          .collection('Poll')
          .add(poll.toJson())
          .then((value) {
        // Add each poll data item to the subcollection
        for (final data in polldata) {
          FirebaseFirestore.instance
              .collection('Poll')
              .doc(value.id)
              .collection('PollData')
              .add(data);
        }
      });
      res = 'Success';
    } catch (err) {
      res = 'Failure: ${err.toString()}';
    }
    return res;
  }

  pollVoting(String option, pollId, doc) async {
    // Assuming you have a way to identify the current user
    String userId = auth.currentUser!.uid; // Replace with actual user ID

    try {
      // Step 1: Retrieve the document
      DocumentSnapshot docSnapshot = await FirebaseFirestore.instance
          .collection('Poll')
          .doc(pollId)
          .collection('PollData')
          .doc(doc.id)
          .get();

      // Step 2: Get the current options array
      List<dynamic> options = docSnapshot['options'];

      // Step 3: Find the specific option and update its votes
      for (var opt in options) {
        if (opt['option'] == option) {
          // Append the userId to the votes array
          opt['votes'].contains(userId)
              ? opt['votes'].remove(userId)
              : opt['votes'].add(userId);
        } else {
          if (opt['votes'].contains(userId)) opt['votes'].remove(userId);
        }
      }

      // Step 4: Update the document with the modified options array
      await FirebaseFirestore.instance
          .collection('Poll')
          .doc(pollId)
          .collection('PollData')
          .doc(doc.id)
          .update({
        'options': options,
      });
    } catch (e) {
      return 'Failure ${e.toString()}';
    }
  }

  sndGrpJinReq(Contxtuser user, String grpId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('Resourcing_chats')
          .doc(grpId)
          .update({
        'requests': FieldValue.arrayUnion(['${user.userId}__${user.usrName}']),
      });
      if (context.mounted) {
        showSnackBar(context: context, content: "Request sent");
      }
    } catch (err) {
      if (context.mounted) {
        showSnackBar(context: context, content: "Request sending failed");
      }
    }
  }

  remfrmGrp(String userIdName, String grpId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('Resourcing_chats')
          .doc(grpId)
          .update({
        'members': FieldValue.arrayRemove([userIdName]),
      });
      if (context.mounted) {
        showSnackBar(context: context, content: "User Removed");
      }
      return 'Success';
    } catch (err) {
      if (context.mounted) {
        showSnackBar(context: context, content: "User remove request failed");
      }
      return 'Failure';
    }
  }

  aprvGrpReq(String usrIdName, String grpId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('Resourcing_chats')
          .doc(grpId)
          .update({
        'requests': FieldValue.arrayRemove([usrIdName]),
      });
      await FirebaseFirestore.instance
          .collection('Resourcing_chats')
          .doc(grpId)
          .update({
        'members': FieldValue.arrayUnion([usrIdName]),
      });
      if (context.mounted) {
        showSnackBar(context: context, content: "Request approved");
      }
      return 'Success';
    } catch (err) {
      if (context.mounted) {
        showSnackBar(context: context, content: "Failed approve request");
      }
      return 'Failure';
    }
  }

  Future<String> createResourcingGroup(selectedImage, resName, resDesc) async {
    String res = '';
    try {
      Contxtuser? userdata =
          await ref.read(authRepositoryProvider).getCurrentUserData();
      if (userdata == null) {
        return "Failure";
      }
      final String userName = userdata.usrName;
      final groupId = const Uuid().v4();

      String? imageUrl;
      if (selectedImage != null) {
        final imageFile = File(selectedImage!.path);
        final imageBytes = await imageFile.readAsBytes();
        final decodedImage = img.decodeImage(imageBytes);
        final resizedImage = img.copyResize(decodedImage!, width: 500);
        final compressedImageBytes = img.encodeJpg(resizedImage, quality: 50);

        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/compressed_image.jpg');
        await tempFile.writeAsBytes(compressedImageBytes);

        final storageRef = firebaseStorage.ref();
        final uploadTask = storageRef
            .child('Resource_chats/group_images/${const Uuid().v4()}.jpg')
            .putFile(tempFile);

        await uploadTask.whenComplete(() async {
          imageUrl = await uploadTask.snapshot.ref.getDownloadURL();
        });
      }

      PeopleResourcingModel data = PeopleResourcingModel(
        resoucingId: groupId,
        resoucingName: resName,
        resoucingDescription: resDesc,
        createdAt: DateTime.now(),
        createdBy: userName,
        imageUrl: imageUrl,
        members: ['${userdata.userId}__${userdata.usrName}'],
        likes: [],
        dislikes: [],
        requests: [],
        messages: [],
        lastMessageSentBy: userName,
        lastMessageText: 'Welcome to the group!',
      );
      // Create new group document in Firestore
      await firestore
          .collection('Resourcing_chats')
          .doc(groupId)
          .set(data.toMap());
      res = 'Success';
    } catch (err) {
      res = 'Failure ${err.toString()}';
    }
    return res;
  }

  Future<String> sendResourcingMessages(
      pickedfile, groupId, msgtext, selectedRecipient) async {
    String res = '';

    try {
      Contxtuser? userdata =
          await ref.read(authRepositoryProvider).getCurrentUserData();
      if (userdata == null) {
        return "Failure";
      }
      final String userName = userdata.usrName;
      String? imgurl;
      if (pickedfile != null) {
        // Upload image to Firebase Storage

        final storageRef = firebaseStorage.ref();

        final uploadTask = storageRef
            .child(
                'Resourcing_media/${const Uuid().v4()}${lookupMimeType(pickedfile!.path)}')
            .putFile(pickedfile!);
        try {
          await uploadTask.whenComplete(() async {
            imgurl = await uploadTask.snapshot.ref.getDownloadURL();
            // Send message with file URL
            await firestore
                .collection('Resourcing_chats')
                .doc(groupId)
                .collection('messages')
                .add({
              'messageText': msgtext,
              'sender': userName,
              'timestamp': Timestamp.now(),
              'fileUrl': imgurl,
              'recipient': selectedRecipient,
            });
            // ... (Reset and scroll) ...
          });
        } on FirebaseException catch (e) {
          // Handle Firebase Storage upload errors
          res = 'Failure ${e.message}';
        }
      } else {
        // Send text message
        await firestore
            .collection('Resourcing_chats')
            .doc(groupId)
            .collection('messages')
            .add({
          'messageText': msgtext,
          'sender': userName,
          'senderId': auth.currentUser!.uid,
          'timestamp': Timestamp.now(),
          'fileUrl': imgurl,
          'recipient': selectedRecipient,
        });
      }
      res = 'Success';
    } catch (err) {
      res = 'Failure${err.toString()}';
    }
    return res;
  }
}
