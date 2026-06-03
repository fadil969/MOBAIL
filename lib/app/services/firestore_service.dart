import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../models/kuis_result_model.dart';
import '../models/history_materi_model.dart';
import '../models/materi_model.dart';
import '../models/soal_model.dart';
import '../utils/reward_config.dart';

class QuizCompletionSummary {
  final String resultId;
  final int rewardCoins;
  final bool nextLevelUnlocked;
  final int? unlockedLevel;

  const QuizCompletionSummary({
    required this.resultId,
    required this.rewardCoins,
    required this.nextLevelUnlocked,
    this.unlockedLevel,
  });
}

class QuizLevelProgress {
  final List<int> unlockedLevels;
  final int visibleLevel;

  const QuizLevelProgress({
    required this.unlockedLevels,
    required this.visibleLevel,
  });
}

class Top1RewardStatus {
  final bool isTop1;
  final bool canClaim;
  final bool alreadyClaimed;
  final DateTime? top1Since;

  const Top1RewardStatus({
    required this.isTop1,
    required this.canClaim,
    required this.alreadyClaimed,
    this.top1Since,
  });
}

class FirestoreService extends GetxService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ══════════════════════════════════════════════════════════════
  //  COLLECTIONS
  // ══════════════════════════════════════════════════════════════
  CollectionReference get _users => _db.collection('users');
  CollectionReference get _kuisResults => _db.collection('kuis_results');
  CollectionReference get _historyMateri => _db.collection('history_materi');
  CollectionReference get _leaderboard => _db.collection('leaderboard');
  CollectionReference get _materi => _db.collection('materi');
  CollectionReference get _soal => _db.collection('soal');
  CollectionReference get _tersimpan => _db.collection('tersimpan');

  Future<String> firestoreDebugAuthContext() async {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) {
      return 'uid=- role=- isAdmin=false';
    }

    try {
      final doc = await _users.doc(uid).get();
      final data = doc.data() as Map<String, dynamic>? ?? {};
      final role = '${data['role'] ?? '-'}';
      final isAdmin = data['isAdmin'] == true;
      return 'uid=$uid role=$role isAdmin=$isAdmin';
    } catch (e) {
      return 'uid=$uid role=<read-error:$e> isAdmin=<unknown>';
    }
  }

  String languageKey(String languageName) {
    return languageName
        .toLowerCase()
        .replaceAll('bahasa ', '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  Future<void> ensureUserDefaults(String uid) async {
    final userRef = _users.doc(uid);
    final doc = await userRef.get();
    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>? ?? {};
    final updates = <String, dynamic>{};

    if (!data.containsKey('coins')) updates['coins'] = 0;
    if (!data.containsKey('ownedBorders')) {
      updates['ownedBorders'] = ['basic_learner'];
    }
    if (!data.containsKey('activeBorderId')) {
      updates['activeBorderId'] = 'basic_learner';
    }
    if (!data.containsKey('unlockedLevels')) {
      updates['unlockedLevels'] = <String, dynamic>{};
    }
    if (!data.containsKey('visibleLevels')) {
      updates['visibleLevels'] = <String, dynamic>{};
    }
    if (!data.containsKey('updatedAt')) {
      updates['updatedAt'] = FieldValue.serverTimestamp();
    }

    if (updates.isNotEmpty) {
      await userRef.set(updates, SetOptions(merge: true));
    }
  }

  // ══════════════════════════════════════════════════════════════
  //  USER
  // ══════════════════════════════════════════════════════════════

  Future<UserModel?> getUser(String uid) async {
    await ensureUserDefaults(uid);
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(
      doc as DocumentSnapshot<Map<String, dynamic>>,
    );
  }

  Stream<UserModel?> userStream(String uid) async* {
    await ensureUserDefaults(uid);
    yield* _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(
        doc as DocumentSnapshot<Map<String, dynamic>>,
      );
    });
  }

  Future<void> updateUserProfile(
    String uid, {
    String? name,
    String? photoUrl,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (data.isNotEmpty) {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _users.doc(uid).update(data);
      await updateLeaderboardProfile(uid, nickname: name, photoUrl: photoUrl);
    }
  }

  Future<void> updateUserStats(
    String uid, {
    required int addScore,
    bool addGame = true,
    bool addAchievement = false,
  }) async {
    await _users.doc(uid).update({
      'totalScore': FieldValue.increment(addScore),
      if (addGame) 'totalGames': FieldValue.increment(1),
      if (addAchievement) 'totalAchievements': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  COMPLETE KUIS — simpan result + update user + update leaderboard
  // ══════════════════════════════════════════════════════════════

  Future<QuizCompletionSummary> completeKuisResult({
    required String uid,
    required String userName,
    required String bahasa,
    required String islandName,
    required int score,
    required int totalQuestions,
    required int correctAnswers,
    required int level,
    String? attemptId,
  }) async {
    await ensureUserDefaults(uid);

    final cleanAttemptId = attemptId
        ?.trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
    final resultRef = cleanAttemptId != null && cleanAttemptId.isNotEmpty
        ? _kuisResults.doc('${uid}_$cleanAttemptId')
        : _kuisResults.doc();
    final userRef = _users.doc(uid);
    final leaderboardRef = _leaderboard.doc(uid);
    final language = languageKey(bahasa);

    var rewardCoins = 0;
    var nextLevelUnlocked = false;
    int? unlockedLevel;

    try {
      await _db.runTransaction((transaction) async {
        final resultSnap = await transaction.get(resultRef);
        if (resultSnap.exists) {
          final resultData = resultSnap.data() as Map<String, dynamic>? ?? {};
          rewardCoins = ((resultData['rewardCoins'] as num?) ?? 0).toInt();
          return;
        }

        final userSnap = await transaction.get(userRef);
        final leaderboardSnap = await transaction.get(leaderboardRef);
        if (!userSnap.exists) {
          throw Exception('User tidak ditemukan.');
        }

        final userData = userSnap.data() as Map<String, dynamic>? ?? {};
        final currentCoins = userData['coins'] ?? 0;
        final currentTotalScore = userData['totalScore'] ?? 0;
        final currentGames = userData['totalGames'] ?? 0;
        final currentAchievements = userData['totalAchievements'] ?? 0;
        final nickname =
            (userData['name'] as String?)?.trim().isNotEmpty == true
            ? userData['name'] as String
            : userName;
        final photoUrl = userData['photoUrl'];
        final activeBorderId = userData['activeBorderId'] ?? 'basic_learner';

        rewardCoins = correctAnswers * RewardConfig.coinPerCorrectAnswer;

        final rawUnlockedLevels =
            (userData['unlockedLevels'] as Map<String, dynamic>?) ?? {};
        final currentLevels =
            ((rawUnlockedLevels[language] as List?) ?? const [1])
                .whereType<num>()
                .map((value) => value.toInt())
                .toSet()
                .toList();
        currentLevels.add(1);

        final nextLevel = level + 1;
        nextLevelUnlocked = !currentLevels.contains(nextLevel);
        if (nextLevelUnlocked) {
          currentLevels.add(nextLevel);
          unlockedLevel = nextLevel;
        }
        currentLevels.sort();

        final rawVisibleLevels =
            (userData['visibleLevels'] as Map<String, dynamic>?) ?? {};
        final currentVisibleLevel =
            ((rawVisibleLevels[language] as num?) ?? 2).toInt();
        var nextVisibleLevel = currentVisibleLevel < 2
            ? 2
            : currentVisibleLevel;
        if (nextVisibleLevel < nextLevel) nextVisibleLevel = nextLevel;
        if (level.isOdd && nextVisibleLevel < level + 3) {
          nextVisibleLevel = level + 3;
        }

        final newTotalScore = currentTotalScore + score;

        // Simpan hasil kuis dengan isCompleted: true
        transaction.set(resultRef, {
          'uid': uid,
          'userName': nickname,
          'bahasa': bahasa,
          'islandName': islandName,
          'score': score,
          'totalQuestions': totalQuestions,
          'correctAnswers': correctAnswers,
          'level': level,
          'rewardCoins': rewardCoins,
          'rewardClaimed': rewardCoins > 0,
          if (cleanAttemptId != null && cleanAttemptId.isNotEmpty)
            'attemptId': cleanAttemptId,
          'isCompleted': true,
          'completedAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        transaction.update(userRef, {
          'coins': currentCoins + rewardCoins,
          'totalScore': newTotalScore,
          'totalGames': currentGames + 1,
          'totalAchievements': currentAchievements,
          'unlockedLevels.$language': currentLevels,
          'visibleLevels.$language': nextVisibleLevel,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        final leaderboardData =
            leaderboardSnap.data() as Map<String, dynamic>? ?? {};
        final currentLeaderboardScore =
            ((leaderboardData['score'] as num?) ?? 0).toInt();
        final nextLeaderboardData = <String, dynamic>{
          'uid': uid,
          'nickname': nickname,
          'name': nickname,
          'photoUrl': photoUrl,
          'activeBorderId': activeBorderId,
          'score': currentLeaderboardScore + score,
          'totalScore': newTotalScore,
          'lastPlayedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (!leaderboardSnap.exists) {
          nextLeaderboardData.addAll({
            'top1Since': null,
            'top1RewardClaimed': false,
            'top1RewardClaimedAt': null,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }

        transaction.set(
          leaderboardRef,
          nextLeaderboardData,
          SetOptions(merge: true),
        );
      });

      // BUG FIX: debug print setelah transaksi berhasil
      debugPrint(
        'SAVE_QUIZ_RESULT_SUCCESS: uid=$uid resultId=${resultRef.id} '
        'score=$score bahasa=$bahasa island=$islandName level=$level '
        'rewardCoins=$rewardCoins isCompleted=true',
      );
      debugPrint('UPDATE_LEADERBOARD_SUCCESS: uid=$uid score updated');
    } catch (e, stackTrace) {
      debugPrint('SAVE_QUIZ_RESULT_ERROR: $e');
      debugPrint('SAVE_QUIZ_RESULT_STACKTRACE: $stackTrace');
      rethrow;
    }

    try {
      await syncLeaderboardTop1State(currentUid: uid);
    } catch (e, stackTrace) {
      debugPrint('LEADERBOARD_TOP1_SYNC_ERROR: $e');
      debugPrint('LEADERBOARD_TOP1_SYNC_STACKTRACE: $stackTrace');
    }

    return QuizCompletionSummary(
      resultId: resultRef.id,
      rewardCoins: rewardCoins,
      nextLevelUnlocked: nextLevelUnlocked,
      unlockedLevel: unlockedLevel,
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  KUIS RESULT (History Kuis)
  // ══════════════════════════════════════════════════════════════

  Future<void> saveKuisResult(KuisResultModel result) async {
    await completeKuisResult(
      uid: result.uid,
      userName: result.userName,
      bahasa: result.bahasa,
      islandName: result.islandName,
      score: result.score,
      totalQuestions: result.totalQuestions,
      correctAnswers: result.correctAnswers,
      level: result.level,
    );
  }

  /// Ambil riwayat kuis user — filter uid + isCompleted, urut completedAt desc
  Future<List<KuisResultModel>> getKuisHistory(String uid) async {
    final snap = await _kuisResults.where('uid', isEqualTo: uid).get();
    final list = snap.docs
        .map(
          (d) => KuisResultModel.fromFirestore(
            d as DocumentSnapshot<Map<String, dynamic>>,
          ),
        )
        .where((item) => item.isCompleted)
        .toList();
    list.sort((a, b) {
      final dateA = a.completedAt ?? a.createdAt;
      final dateB = b.completedAt ?? b.createdAt;
      return dateB.compareTo(dateA);
    });
    debugPrint('HISTORY_KUIS_COUNT: ${list.length}');
    return list;
  }

  // ══════════════════════════════════════════════════════════════
  //  HISTORY MATERI
  // ══════════════════════════════════════════════════════════════

  Future<void> addHistoryMateri(String uid, MateriHistoryModel item) async {
    final materiId = item.materiId.isNotEmpty ? item.materiId : item.bahasa;
    final docId = '${uid}_$materiId';
    await _historyMateri.doc(docId).set({
      ...item.toMap(),
      'uid': uid,
      'materiId': materiId,
      'id_materi': materiId,
      'title': item.name,
      'image': item.image,
      'lastReadAt': FieldValue.serverTimestamp(),
      'readCount': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<List<MateriHistoryModel>> getHistoryMateri(String uid) async {
    return historyMateriStream(uid).first;
  }

  // ══════════════════════════════════════════════════════════════
  //  LEADERBOARD
  // ══════════════════════════════════════════════════════════════

  Stream<List<MateriHistoryModel>> historyMateriStream(
    String uid, {
    bool cleanupInvalid = true,
  }) {
    late StreamController<List<MateriHistoryModel>> controller;
    StreamSubscription<QuerySnapshot>? historySubscription;
    StreamSubscription<QuerySnapshot>? materiSubscription;
    QuerySnapshot? historySnapshot;
    QuerySnapshot? materiSnapshot;
    final cleanupQueue = <String>{};

    Future<void> emit() async {
      final historySnap = historySnapshot;
      final materiSnap = materiSnapshot;
      if (historySnap == null || materiSnap == null) return;

      final materiByKey = <String, QueryDocumentSnapshot>{};
      for (final doc in materiSnap.docs) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        for (final key in _materiIdentityKeys(doc.id, data)) {
          materiByKey[key] = doc;
        }
      }

      final validHistory = <MateriHistoryModel>[];
      final invalidHistoryRefs = <DocumentReference>[];

      for (final doc in historySnap.docs) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final matchedMateri = _findMateriForHistory(
          uid: uid,
          historyDocId: doc.id,
          historyData: data,
          materiByKey: materiByKey,
        );

        if (matchedMateri == null) {
          invalidHistoryRefs.add(doc.reference);
          continue;
        }

        final materiData = matchedMateri.data() as Map<String, dynamic>? ?? {};
        validHistory.add(
          _historyFromValidMateri(
            historyDocId: doc.id,
            historyData: data,
            materiDoc: matchedMateri,
            materiData: materiData,
          ),
        );
      }

      validHistory.sort((a, b) {
        final dateA = a.lastReadAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final dateB = b.lastReadAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return dateB.compareTo(dateA);
      });

      if (!controller.isClosed) controller.add(validHistory);

      if (cleanupInvalid && invalidHistoryRefs.isNotEmpty) {
        await _cleanupInvalidHistoryMateri(invalidHistoryRefs, cleanupQueue);
      }
    }

    controller = StreamController<List<MateriHistoryModel>>.broadcast(
      onListen: () {
        historySubscription = _historyMateri
            .where('uid', isEqualTo: uid)
            .snapshots()
            .listen(
              (snap) {
                historySnapshot = snap;
                unawaited(emit());
              },
              onError: controller.addError,
            );
        materiSubscription = _materi.snapshots().listen(
          (snap) {
            materiSnapshot = snap;
            unawaited(emit());
          },
          onError: controller.addError,
        );
      },
      onCancel: () async {
        await historySubscription?.cancel();
        await materiSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  QueryDocumentSnapshot? _findMateriForHistory({
    required String uid,
    required String historyDocId,
    required Map<String, dynamic> historyData,
    required Map<String, QueryDocumentSnapshot> materiByKey,
  }) {
    for (final key in _historyMateriIdentityKeys(uid, historyDocId, historyData)) {
      final materi = materiByKey[key];
      if (materi != null) return materi;
    }
    return null;
  }

  MateriHistoryModel _historyFromValidMateri({
    required String historyDocId,
    required Map<String, dynamic> historyData,
    required QueryDocumentSnapshot materiDoc,
    required Map<String, dynamic> materiData,
  }) {
    return MateriHistoryModel(
      id: historyDocId,
      materiId: materiDoc.id,
      bahasa: '${materiData['bahasa'] ?? historyData['bahasa'] ?? ''}',
      name: '${materiData['name'] ?? historyData['name'] ?? ''}',
      description:
          '${materiData['description'] ?? historyData['description'] ?? ''}',
      image: '${materiData['image'] ?? historyData['image'] ?? ''}',
      imageUrl: '${materiData['imageUrl'] ?? historyData['imageUrl'] ?? ''}',
      lastReadAt: (historyData['lastReadAt'] as Timestamp?)?.toDate(),
    );
  }

  Set<String> _materiIdentityKeys(String docId, Map<String, dynamic> data) {
    return _normalizedIdentityKeys([
      docId,
      data['id'],
      data['materiId'],
      data['id_materi'],
      data['bahasa'],
    ]);
  }

  Set<String> _historyMateriIdentityKeys(
    String uid,
    String docId,
    Map<String, dynamic> data,
  ) {
    final strippedDocId = docId.startsWith('${uid}_')
        ? docId.substring(uid.length + 1)
        : docId;
    return _normalizedIdentityKeys([
      strippedDocId,
      data['materiId'],
      data['id_materi'],
      data['id'],
      data['bahasa'],
    ]);
  }

  Set<String> _normalizedIdentityKeys(List<dynamic> values) {
    final keys = <String>{};
    for (final value in values) {
      final raw = '${value ?? ''}'.trim();
      if (raw.isEmpty) continue;
      keys.add(raw);
      keys.add(raw.toLowerCase());
      keys.add(languageKey(raw));
    }
    keys.remove('');
    return keys;
  }

  Future<void> _cleanupInvalidHistoryMateri(
    List<DocumentReference> refs,
    Set<String> cleanupQueue,
  ) async {
    final refsToDelete = refs.where((ref) => cleanupQueue.add(ref.path)).toList();
    if (refsToDelete.isEmpty) return;

    try {
      var batch = _db.batch();
      var count = 0;
      for (final ref in refsToDelete) {
        batch.delete(ref);
        count++;
        if (count == 450) {
          await batch.commit();
          batch = _db.batch();
          count = 0;
        }
      }
      if (count > 0) await batch.commit();
    } catch (e, stackTrace) {
      debugPrint('HISTORY_MATERI_CLEANUP_ERROR: $e');
      debugPrint('HISTORY_MATERI_CLEANUP_STACKTRACE: $stackTrace');
    } finally {
      for (final ref in refsToDelete) {
        cleanupQueue.remove(ref.path);
      }
    }
  }

  List<Map<String, dynamic>> _rankLeaderboardDocs(
    List<QueryDocumentSnapshot> docs, {
    required int limit,
  }) {
    final list = docs
        .map((doc) {
          final data = doc.data() as Map<String, dynamic>? ?? {};
          return {...data, 'id': doc.id, 'uid': data['uid'] ?? doc.id};
        })
        .where((entry) {
          return (((entry['score'] as num?) ?? 0).toInt()) > 0;
        })
        .toList();

    list.sort((a, b) {
      final scoreCompare = (((b['score'] as num?) ?? 0).toInt()).compareTo(
        (((a['score'] as num?) ?? 0).toInt()),
      );
      if (scoreCompare != 0) return scoreCompare;

      final dateA =
          (a['lastPlayedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final dateB =
          (b['lastPlayedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA);
    });

    return list.take(limit).toList();
  }

  Future<List<Map<String, dynamic>>> _attachLeaderboardUserState(
    List<Map<String, dynamic>> entries,
  ) async {
    if (entries.isEmpty) return entries;

    final userDocs = await Future.wait(
      entries.map((entry) => _users.doc('${entry['uid']}').get()),
    );

    return List.generate(entries.length, (index) {
      final userData =
          userDocs[index].data() as Map<String, dynamic>? ?? const {};
      return {
        ...entries[index],
        'activeBorderId':
            userData['activeBorderId'] ??
            entries[index]['activeBorderId'] ??
            'basic_learner',
        'photoUrl': userData['photoUrl'] ?? entries[index]['photoUrl'],
        'nickname':
            userData['name'] ??
            entries[index]['nickname'] ??
            entries[index]['name'],
        'name':
            userData['name'] ??
            entries[index]['name'] ??
            entries[index]['nickname'],
      };
    });
  }

  Future<List<Map<String, dynamic>>> getLeaderboard({int limit = 20}) async {
    final snap = await _leaderboard.get();
    final ranked = _rankLeaderboardDocs(snap.docs, limit: limit);
    return _attachLeaderboardUserState(ranked);
  }

  /// Stream leaderboard realtime — dipakai LeaderboardController via .listen()
  Stream<List<Map<String, dynamic>>> leaderboardStream({int limit = 20}) {
    return _leaderboard.snapshots().asyncMap((snap) async {
      final ranked = _rankLeaderboardDocs(snap.docs, limit: limit);
      return _attachLeaderboardUserState(ranked);
    });
  }

  Future<void> updateLeaderboardProfile(
    String uid, {
    String? nickname,
    String? photoUrl,
  }) async {
    final ref = _leaderboard.doc(uid);
    final doc = await ref.get();
    if (!doc.exists) return;

    final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
    if (nickname != null) {
      data['nickname'] = nickname;
      data['name'] = nickname;
    }
    if (photoUrl != null) data['photoUrl'] = photoUrl;

    await ref.update(data);
    debugPrint('UPDATE_LEADERBOARD_SUCCESS: profile updated uid=$uid');
  }

  Future<void> syncLeaderboardTop1State({String? currentUid}) async {
    final topList = await getLeaderboard(limit: 1);
    if (topList.isEmpty) return;

    final topUid = '${topList.first['uid'] ?? topList.first['id'] ?? ''}';
    if (currentUid != null && topUid != currentUid) return;

    final topRef = _leaderboard.doc(topUid);
    final topDoc = await topRef.get();
    final topData = topDoc.data() as Map<String, dynamic>? ?? {};
    if (topData['top1Since'] == null) {
      await topRef.set({
        'top1Since': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<Top1RewardStatus> getTop1RewardStatus(String uid) async {
    await syncLeaderboardTop1State(currentUid: uid);

    final topList = await getLeaderboard(limit: 1);
    if (topList.isEmpty || topList.first['uid'] != uid) {
      return const Top1RewardStatus(
        isTop1: false,
        canClaim: false,
        alreadyClaimed: false,
      );
    }

    final topDoc = await _leaderboard.doc(uid).get();
    final data = topDoc.data() as Map<String, dynamic>? ?? {};
    final alreadyClaimed = data['top1RewardClaimed'] == true;
    final top1Since = (data['top1Since'] as Timestamp?)?.toDate();

    return Top1RewardStatus(
      isTop1: true,
      canClaim: !alreadyClaimed,
      alreadyClaimed: alreadyClaimed,
      top1Since: top1Since,
    );
  }

  Future<void> claimTop1Reward(String uid) async {
    final status = await getTop1RewardStatus(uid);
    if (!status.isTop1 || !status.canClaim || status.alreadyClaimed) {
      throw Exception('Syarat klaim hadiah Top 1 belum terpenuhi.');
    }

    final topList = await getLeaderboard(limit: 1);
    if (topList.isEmpty || topList.first['uid'] != uid) {
      throw Exception('Hadiah Top 1 hanya untuk peringkat 1 saat ini.');
    }

    final userRef = _users.doc(uid);
    final leaderboardRef = _leaderboard.doc(uid);

    await _db.runTransaction((transaction) async {
      final userSnap = await transaction.get(userRef);
      final leaderboardSnap = await transaction.get(leaderboardRef);
      if (!userSnap.exists || !leaderboardSnap.exists) {
        throw Exception('Data user atau leaderboard tidak ditemukan.');
      }

      final leaderboardData =
          leaderboardSnap.data() as Map<String, dynamic>? ?? {};
      if (leaderboardData['top1RewardClaimed'] == true) {
        throw Exception('Hadiah Top 1 sudah diklaim.');
      }

      transaction.update(userRef, {
        'coins': FieldValue.increment(RewardConfig.top1RewardCoins),
        'ownedBorders': FieldValue.arrayUnion([RewardConfig.top1BorderId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(leaderboardRef, {
        'uid': uid,
        'top1RewardClaimed': true,
        'top1RewardClaimedAt': FieldValue.serverTimestamp(),
        'top1RewardClaimedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> buyBorder({
    required String uid,
    required String borderId,
    required int price,
  }) async {
    if (borderId == RewardConfig.top1BorderId) {
      throw Exception('Border Limited Top 1 tidak bisa dibeli.');
    }

    final userRef = _users.doc(uid);
    await ensureUserDefaults(uid);

    await _db.runTransaction((transaction) async {
      final userSnap = await transaction.get(userRef);
      if (!userSnap.exists) throw Exception('User tidak ditemukan.');

      final data = userSnap.data() as Map<String, dynamic>? ?? {};
      final coins = data['coins'] ?? 0;
      final ownedBorders = List<String>.from(
        data['ownedBorders'] ?? const ['basic_learner'],
      );
      if (ownedBorders.contains(borderId)) return;
      if (coins < price) throw Exception('Koin tidak cukup.');

      transaction.update(userRef, {
        'coins': coins - price,
        'ownedBorders': FieldValue.arrayUnion([borderId]),
        'activeBorderId': borderId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    await _leaderboard.doc(uid).set({
      'activeBorderId': borderId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> selectBorder({
    required String uid,
    required String borderId,
  }) async {
    final userRef = _users.doc(uid);
    await ensureUserDefaults(uid);

    await _db.runTransaction((transaction) async {
      final userSnap = await transaction.get(userRef);
      if (!userSnap.exists) throw Exception('User tidak ditemukan.');

      final data = userSnap.data() as Map<String, dynamic>? ?? {};
      final ownedBorders = List<String>.from(
        data['ownedBorders'] ?? const ['basic_learner'],
      );
      if (!ownedBorders.contains(borderId)) {
        throw Exception('Border belum dimiliki.');
      }

      transaction.update(userRef, {
        'activeBorderId': borderId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    await _leaderboard.doc(uid).set({
      'activeBorderId': borderId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<int>> getUnlockedLevels(String uid, String languageName) async {
    await ensureUserDefaults(uid);
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return const [1];

    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawMap = (data['unlockedLevels'] as Map<String, dynamic>?) ?? {};
    final key = languageKey(languageName);
    final rawLevels = rawMap[key] as List?;
    if (rawLevels == null || rawLevels.isEmpty) return const [1];

    final levels =
        rawLevels
            .whereType<num>()
            .map((value) => value.toInt())
            .toSet()
            .toList()
          ..sort();
    return levels.isEmpty ? const [1] : levels;
  }

  Future<QuizLevelProgress> getQuizLevelProgress(
    String uid,
    String languageName,
  ) async {
    await ensureUserDefaults(uid);
    final doc = await _users.doc(uid).get();
    if (!doc.exists) {
      return const QuizLevelProgress(unlockedLevels: [1], visibleLevel: 2);
    }

    final data = doc.data() as Map<String, dynamic>? ?? {};
    final key = languageKey(languageName);
    final rawUnlockedMap =
        (data['unlockedLevels'] as Map<String, dynamic>?) ?? {};
    final unlocked =
        ((rawUnlockedMap[key] as List?) ?? const [1])
            .whereType<num>()
            .map((value) => value.toInt())
            .toSet()
            .toList()
          ..add(1)
          ..sort();

    final rawVisibleMap =
        (data['visibleLevels'] as Map<String, dynamic>?) ?? {};
    var visibleLevel = ((rawVisibleMap[key] as num?) ?? 2).toInt();
    if (visibleLevel < 2) visibleLevel = 2;

    return QuizLevelProgress(
      unlockedLevels: unlocked,
      visibleLevel: visibleLevel,
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  MATERI
  // ══════════════════════════════════════════════════════════════

  Future<List<MateriModel>> getAllMateri() async {
    final snap = await _materi.orderBy('name').get();
    return snap.docs
        .map(
          (d) => MateriModel.fromFirestore(
            d as DocumentSnapshot<Map<String, dynamic>>,
          ),
        )
        .toList();
  }

  Stream<List<MateriModel>> materiStream() {
    return _materi.orderBy('name').snapshots().map((snap) {
      return snap.docs
          .map(
            (d) => MateriModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();
    });
  }

  Future<MateriModel?> getMateriByBahasa(String bahasa) async {
    final snap = await _materi
        .where('bahasa', isEqualTo: bahasa.toLowerCase())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return MateriModel.fromFirestore(
      snap.docs.first as DocumentSnapshot<Map<String, dynamic>>,
    );
  }

  Stream<MateriModel?> materiByBahasaStream(String bahasa) {
    return _materi
        .where('bahasa', isEqualTo: bahasa.toLowerCase())
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return MateriModel.fromFirestore(
            snap.docs.first as DocumentSnapshot<Map<String, dynamic>>,
          );
        });
  }

  // ══════════════════════════════════════════════════════════════
  //  SOAL KUIS
  // ══════════════════════════════════════════════════════════════

  Future<List<SoalModel>> getSoalByBahasa(
    String bahasa, {
    int level = 1,
  }) async {
    final snap = await _soal.where('bahasa', isEqualTo: bahasa).get();
    final list = snap.docs
        .map(
          (d) => SoalModel.fromFirestore(
            d as DocumentSnapshot<Map<String, dynamic>>,
          ),
        )
        .where((item) {
          final isActive = item.status.toLowerCase() != 'inactive';
          final matchesLevel = item.level == level;
          return isActive && matchesLevel;
        })
        .toList();
    list.shuffle();
    return list.take(10).toList();
  }

  Stream<List<SoalModel>> soalByBahasaStream(
    String bahasa, {
    int level = 1,
  }) {
    return _soal.where('bahasa', isEqualTo: bahasa).snapshots().map((snap) {
      final list = snap.docs
          .map(
            (d) => SoalModel.fromFirestore(
              d as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .where((item) {
            final isActive = item.status.toLowerCase() != 'inactive';
            final matchesLevel = item.level == level;
            return isActive && matchesLevel;
          })
          .toList();
      list.shuffle();
      return list.take(10).toList();
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  TERSIMPAN (Bookmark)
  // ══════════════════════════════════════════════════════════════

  /// Simpan materi sebagai favorit.
  /// docId = ${uid}_${materiId} agar tidak duplikat dan konsisten
  /// dengan unsaveMateri dan isMateriSaved.
  Future<Map<String, dynamic>> saveMateri(
    String uid,
    String bahasa,
    Map<String, String> materiData,
  ) async {
    // BUG FIX: materiId diambil dari materiData['materiId'] ?? bahasa.
    // Di IsiMateriController, dikirim materiData['materiId'] = bahasa,
    // sehingga materiId == bahasa. docId = ${uid}_${bahasa} — konsisten
    // dengan unsaveMateri(uid, bahasa) yang juga pakai ${uid}_$bahasa.
    final materiId = materiData['materiId'] ?? bahasa;
    final docId = '${uid}_$materiId';
    final data = {
      'uid': uid,
      'materiId': materiId,
      'bahasa': bahasa,
      'title': materiData['title'] ?? materiData['name'],
      'name': materiData['name'],
      'description': materiData['description'],
      'image': materiData['image'],
      'imageUrl': materiData['imageUrl'] ?? '',
      'savedAt': FieldValue.serverTimestamp(),
    };

    await _tersimpan.doc(docId).set(data, SetOptions(merge: true));

    debugPrint('SAVE_MATERI_SUCCESS: docId=$docId uid=$uid materiId=$materiId');
    return {...data, 'savedAt': Timestamp.now()};
  }

  /// Hapus dari tersimpan.
  /// docId harus sama dengan yang dipakai saveMateri: ${uid}_$bahasa
  Future<void> unsaveMateri(String uid, String bahasa) async {
    final docId = '${uid}_$bahasa';
    await _tersimpan.doc(docId).delete();
    debugPrint('UNSAVE_MATERI_SUCCESS: docId=$docId uid=$uid');
  }

  /// Cek apakah materi sudah tersimpan oleh user
  Future<bool> isMateriSaved(String uid, String bahasa) async {
    final doc = await _tersimpan.doc('${uid}_$bahasa').get();
    return doc.exists;
  }

  /// Ambil semua materi tersimpan user, filter uid + urut savedAt desc
  Future<List<Map<String, dynamic>>> getTersimpan(String uid) async {
    final snap = await _tersimpan.where('uid', isEqualTo: uid).get();
    final list = snap.docs
        .map((d) => d.data() as Map<String, dynamic>)
        .toList();
    list.sort((a, b) {
      final dateA =
          (a['savedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final dateB =
          (b['savedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA);
    });
    debugPrint('TERSIMPAN_COUNT: ${list.length}');
    return list;
  }

  Future<bool> isAdminUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return false;
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return data['role'] == 'admin' || data['isAdmin'] == true;
  }

  Future<List<Map<String, dynamic>>> adminGetUsers() async {
    final snap = await _users.get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, 'uid': doc.id, ...data};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> adminGetMateri() async {
    final snap = await _materi.get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> adminGetKuisResults() async {
    final snap = await _kuisResults.where('isCompleted', isEqualTo: true).get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> adminGetTersimpan() async {
    final snap = await _tersimpan.get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> adminGetHistoryMateri() async {
    final snap = await _historyMateri.get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> adminGetSoal() async {
    final snap = await _soal.get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      return {'id': doc.id, ...data};
    }).toList();
  }

  Future<void> adminSaveMateri({
    String? id,
    required String bahasa,
    required String name,
    required String description,
    required String image,
    String? imageUrl,
    required String pulau,
    required String status,
    List<Map<String, dynamic>>? konten,
  }) async {
    final docId = (id == null || id.trim().isEmpty)
        ? bahasa
              .toLowerCase()
              .replaceAll('bahasa ', '')
              .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
              .replaceAll(RegExp(r'^_+|_+$'), '')
        : id.trim();

    final data = <String, dynamic>{
      'bahasa': bahasa.trim().toLowerCase(),
      'name': name.trim(),
      'description': description.trim(),
      'image': image.trim(),
      'pulau': pulau.trim(),
      'status': status.trim().toLowerCase(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (imageUrl != null) data['imageUrl'] = imageUrl.trim();
    if (konten != null) data['konten'] = konten;
    if (id == null || id.trim().isEmpty) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }

    await _materi.doc(docId).set(data, SetOptions(merge: true));
  }

  Future<void> adminDeleteMateri(String id) async {
    await _materi.doc(id).delete();
  }

  Future<void> adminSaveSoal({
    String? id,
    required String pulau,
    required String bahasa,
    required int level,
    required String phrase,
    required List<String> options,
    required String correctAnswer,
    required int point,
    required String status,
  }) async {
    final data = {
      'pulau': pulau.trim(),
      'bahasa': bahasa.trim(),
      'level': level,
      'phrase': phrase.trim(),
      'options': options.map((option) => option.trim()).toList(),
      'correctAnswer': correctAnswer.trim(),
      'isTimerMode': false,
      'timerSeconds': 0,
      'point': point,
      'status': status.trim().toLowerCase(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (id == null || id.trim().isEmpty)
        'createdAt': FieldValue.serverTimestamp(),
    };

    final ref = id == null || id.trim().isEmpty
        ? _soal.doc()
        : _soal.doc(id.trim());
    await ref.set(data, SetOptions(merge: true));
  }

  Future<void> adminDeleteSoal(String id) async {
    await _soal.doc(id).delete();
  }

  Future<void> adminUpdateUser(
    String uid, {
    String? name,
    String? role,
    String? status,
  }) async {
    final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
    if (name != null) data['name'] = name.trim();
    if (role != null) data['role'] = role.trim();
    if (status != null) data['status'] = status.trim();
    await _users.doc(uid).set(data, SetOptions(merge: true));
  }

  Future<void> adminDisableUser(String uid) async {
    await adminUpdateUser(uid, status: 'inactive');
  }
}
