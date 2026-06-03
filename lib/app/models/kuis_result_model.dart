import 'package:cloud_firestore/cloud_firestore.dart';

class KuisResultModel {
  final String? id;
  final String uid;
  final String userName;
  final String bahasa;
  final String islandName;
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final int level;
  final int rewardCoins;
  final bool rewardClaimed;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;

  KuisResultModel({
    this.id,
    required this.uid,
    required this.userName,
    required this.bahasa,
    required this.islandName,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    this.level = 1,
    this.rewardCoins = 0,
    this.rewardClaimed = false,
    this.isCompleted = false,
    this.completedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory KuisResultModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return KuisResultModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      userName: data['userName'] ?? '',
      bahasa: data['bahasa'] ?? '',
      islandName: data['islandName'] ?? '',
      score: data['score'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      correctAnswers: data['correctAnswers'] ?? 0,
      level: data['level'] ?? 1,
      rewardCoins: data['rewardCoins'] ?? 0,
      rewardClaimed: data['rewardClaimed'] ?? false,
      isCompleted: data['isCompleted'] ?? false,
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userName': userName,
      'bahasa': bahasa,
      'islandName': islandName,
      'score': score,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'level': level,
      'rewardCoins': rewardCoins,
      'rewardClaimed': rewardClaimed,
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  double get percentage =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;
}
