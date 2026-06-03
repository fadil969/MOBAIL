import 'package:cloud_firestore/cloud_firestore.dart';

class SoalModel {
  final String id;
  final String pulau;
  final String bahasa;
  final int level;
  final String phrase;
  final List<String> options;
  final String correctAnswer;
  final bool isTimerMode;
  final int timerSeconds;
  final int point;
  final String status;

  SoalModel({
    required this.id,
    this.pulau = '',
    required this.bahasa,
    this.level = 1,
    required this.phrase,
    required this.options,
    required this.correctAnswer,
    this.isTimerMode = false,
    this.timerSeconds = 30,
    this.point = 10,
    this.status = 'active',
  });

  factory SoalModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SoalModel(
      id: doc.id,
      pulau: data['pulau'] ?? '',
      bahasa: data['bahasa'] ?? '',
      level: ((data['level'] as num?) ?? 1).toInt(),
      phrase: data['phrase'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswer: data['correctAnswer'] ?? '',
      isTimerMode: data['isTimerMode'] ?? false,
      timerSeconds: ((data['timerSeconds'] as num?) ?? 30).toInt(),
      point: ((data['point'] as num?) ?? 10).toInt(),
      status: data['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pulau': pulau,
      'bahasa': bahasa,
      'level': level,
      'phrase': phrase,
      'options': options,
      'correctAnswer': correctAnswer,
      'isTimerMode': isTimerMode,
      'timerSeconds': timerSeconds,
      'point': point,
      'status': status,
    };
  }
}
