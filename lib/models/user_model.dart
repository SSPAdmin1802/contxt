import 'package:cloud_firestore/cloud_firestore.dart';

class Contxtuser {
  final String usrName;
  final String emailId;
  final List<String> posts;
  final String userId;
  final String bio;
  final String profilePic;
  final int rank;
  final int streak;
  final String phoneNumber;

  Contxtuser({
    required this.usrName,
    required this.userId,
    required this.profilePic,
    required this.emailId,
    required this.posts,
    required this.rank,
    required this.streak,
    required this.phoneNumber,
    required this.bio,
  });

  Map<String, dynamic> toJson() => {
        'usrName': usrName,
        'userId': userId,
        'profilePic': profilePic,
        'emailId': emailId,
        'posts': posts,
        'rank': rank,
        'streak': streak,
        'phoneNumber': phoneNumber,
        'bio':bio,
      };

  static Contxtuser fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;
    return Contxtuser(
      usrName: snapshot['usrName'],
      userId: snapshot['userId'],
      profilePic: snapshot['profilePic'],
      emailId: snapshot['emailId'],
      posts: List<String>.from(snapshot['posts']),
      rank: snapshot['rank'],
      streak: snapshot['streak'],
      phoneNumber: snapshot['phoneNumber'],
      bio: snapshot['bio'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usrName': usrName,
      'userId': userId,
      'profilePic': profilePic,
      'emailId': emailId,
      'posts': posts,
      'rank': rank,
      'streak': streak,
      'phoneNumber': phoneNumber,
      'bio':bio,
    };
  }

  factory Contxtuser.fromMap(Map<String, dynamic> map) {
    return Contxtuser(
      usrName: map['usrName'] ?? '',
      userId: map['userId'] ?? '',
      profilePic: map['profilePic'] ?? '',
      emailId: map['emailId'],
      posts: List<String>.from(map['posts']),
      rank: map['rank'],
      streak: map['streak'],
      phoneNumber: map['phoneNumber'],
      bio: map['bio'],
    );
  }
}
