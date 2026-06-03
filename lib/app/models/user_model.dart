import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime joinDate;
  final int totalScore;
  final int totalGames;
  final int totalAchievements;
  final int coins;
  final List<String> ownedBorders;
  final String activeBorderId;
  final Map<String, List<int>> unlockedLevels;
  final Map<String, int> visibleLevels;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.joinDate,
    this.totalScore = 0,
    this.totalGames = 0,
    this.totalAchievements = 0,
    this.coins = 0,
    this.ownedBorders = const ['basic_learner'],
    this.activeBorderId = 'basic_learner',
    this.unlockedLevels = const {},
    this.visibleLevels = const {},
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final rawUnlockedLevels =
        (data['unlockedLevels'] as Map<String, dynamic>?) ?? {};
    final unlockedLevels = rawUnlockedLevels.map((key, value) {
      final rawList = value is List ? value : const [];
      return MapEntry(
        key,
        rawList
            .whereType<num>()
            .map((level) => level.toInt())
            .toList(growable: false),
      );
    });
    final rawVisibleLevels =
        (data['visibleLevels'] as Map<String, dynamic>?) ?? {};
    final visibleLevels = rawVisibleLevels.map((key, value) {
      return MapEntry(key, ((value as num?) ?? 2).toInt());
    });

    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      joinDate: (data['joinDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalScore: data['totalScore'] ?? 0,
      totalGames: data['totalGames'] ?? 0,
      totalAchievements: data['totalAchievements'] ?? 0,
      coins: data['coins'] ?? 0,
      ownedBorders: List<String>.from(
        data['ownedBorders'] ?? const ['basic_learner'],
      ),
      activeBorderId: data['activeBorderId'] ?? 'basic_learner',
      unlockedLevels: unlockedLevels,
      visibleLevels: visibleLevels,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'joinDate': Timestamp.fromDate(joinDate),
      'totalScore': totalScore,
      'totalGames': totalGames,
      'totalAchievements': totalAchievements,
      'coins': coins,
      'ownedBorders': ownedBorders,
      'activeBorderId': activeBorderId,
      'unlockedLevels': unlockedLevels,
      'visibleLevels': visibleLevels,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Format tanggal bergabung seperti "Bergabung September 2025"
  String get joinDateFormatted {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return 'Bergabung ${months[joinDate.month]} ${joinDate.year}';
  }

  UserModel copyWith({
    String? name,
    String? photoUrl,
    int? totalScore,
    int? totalGames,
    int? totalAchievements,
    int? coins,
    List<String>? ownedBorders,
    String? activeBorderId,
    Map<String, List<int>>? unlockedLevels,
    Map<String, int>? visibleLevels,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      joinDate: joinDate,
      totalScore: totalScore ?? this.totalScore,
      totalGames: totalGames ?? this.totalGames,
      totalAchievements: totalAchievements ?? this.totalAchievements,
      coins: coins ?? this.coins,
      ownedBorders: ownedBorders ?? this.ownedBorders,
      activeBorderId: activeBorderId ?? this.activeBorderId,
      unlockedLevels: unlockedLevels ?? this.unlockedLevels,
      visibleLevels: visibleLevels ?? this.visibleLevels,
    );
  }
}
