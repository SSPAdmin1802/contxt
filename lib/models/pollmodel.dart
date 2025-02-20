// polling_model.dart
class PollingModel {
  String id;
  String desc;
  String title;
  String createdBy;
  String creatorName;
  String createdDate;
  String status;
  String endDate;


  PollingModel({
    required this.id,
    required this.desc,
    required this.title,
    required this.createdBy,
    required this.createdDate,
    required this.status,
    required this.endDate,
    required this.creatorName,

  });

  factory PollingModel.fromJson(Map<String, dynamic> json) {
    return PollingModel(
      id: json['id'],
      desc: json['desc'],
      title: json['title'],
      createdBy: json['createdBy'],
      createdDate: json['createdDate'],
      status: json['status'],
      endDate: json['endDate'],
      creatorName: json['creatorName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'desc': desc,
      'title': title,
      'createdBy': createdBy,
      'createdDate': createdDate,
      'status': status,
      'endDate': endDate,
      'creatorName': creatorName,
    };
  }
}

class PollDetailsModel {
  String pollDesc;
  String pollId; // Reference to the general details
  List<dynamic> options;
  List<int> votes;
  String imageUrl;

  PollDetailsModel({
    required this.pollDesc,
    required this.pollId,
    required this.options,
    required this.votes,
    required this.imageUrl,
  });

  factory PollDetailsModel.fromJson(Map<String, dynamic> json) {
    return PollDetailsModel(
      pollDesc: json['pollDesc'],
      pollId: json['pollId'],
      options: List<dynamic>.from(json['options']),
      votes: List<int>.from(json['votes']),
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pollDesc': pollDesc,
      'pollId': pollId,
      'options': options,
      'votes': votes,
      'imageUrl': imageUrl,
    };
  }
}


