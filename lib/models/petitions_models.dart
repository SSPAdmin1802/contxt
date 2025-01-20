import 'package:cloud_firestore/cloud_firestore.dart';

class PetitionModel {
  final String petitionId;
  final String title;
  final String createdBy;
  final DateTime createdon;
  final String description;
  final String petitionType;
  final String status;
  final List mediaUrls;
  final List signatures;
  final List disagrees;

  PetitionModel({
    required this.petitionId,
    required this.title,
    required this.createdBy,
    required this.createdon,
    required this.description,
    required this.petitionType,
    required this.status,
    required this.mediaUrls,
    required this.signatures,
    required this.disagrees,
  });

  factory PetitionModel.fromMap(Map<String, dynamic> data) {
    return PetitionModel(
      petitionId: data['petitionId'] ?? '',
      title: data['title'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdon: data['createdon'] ?? '',
      description: data['description'] ?? '',
      petitionType: data['petitionType'] ?? '',
      status: data['status'] ?? '',
      mediaUrls: List.from(data['mediaUrls'] ?? []),
      signatures: List.from(data['signatures'] ?? []),
      disagrees: List.from(data['disagrees'] ?? []),
    );
  }

  factory PetitionModel.fromDocument(DocumentSnapshot doc) {
    return PetitionModel(
      petitionId: doc['petitionId'],
      title: doc['title'],
      createdBy: doc['createdBy'],
      createdon: doc['createdon'],
      description: doc['description'],
      petitionType: doc['petitionType'],
      status: doc['status'],
      mediaUrls: List.from(doc['mediaUrls']),
      signatures: List.from(doc['signatures']),
      disagrees: List.from(doc['disagrees']),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'petitionId': petitionId,
      'title': title,
      'createdBy': createdBy,
      'createdon': createdon,
      'description': description,
      'petitionType': petitionType,
      'status': status,
      'mediaUrls': mediaUrls,
      'signatures': signatures,
      'disagrees': disagrees,
    };
  }
}
