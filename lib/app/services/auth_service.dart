import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rxn<User> firebaseUser = Rxn<User>();
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      _userDocumentSubscription;

  // BUGFIX: isLoggedIn sebagai RxBool agar Obx() di HomeView reaktif
  // ketika user login/logout, tampilan profil langsung berubah
  final RxBool _isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Pantau perubahan status login secara real-time
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) async {
    await _userDocumentSubscription?.cancel();
    _userDocumentSubscription = null;

    if (user != null) {
      _isLoggedIn.value = true;
      _userDocumentSubscription = _firestore
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((doc) async {
            if (!doc.exists) {
              currentUser.value = null;
              return;
            }
            final data = doc.data() ?? {};
            if (_isInactiveStatus(data['status'])) {
              await logout();
              return;
            }
            currentUser.value = UserModel.fromFirestore(doc);
          });
    } else {
      _isLoggedIn.value = false;
      currentUser.value = null;
    }
  }

  @override
  void onClose() {
    _userDocumentSubscription?.cancel();
    super.onClose();
  }

  // ─── Register ────────────────────────────────────────────────
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = UserModel(
      uid: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
      joinDate: DateTime.now(),
      totalScore: 0,
      totalGames: 0,
      totalAchievements: 0,
    );

    await _firestore
        .collection('users')
        .doc(credential.user!.uid)
        .set(user.toMap());

    await credential.user!.updateDisplayName(name.trim());

    currentUser.value = user;
    return credential;
  }

  // ─── Login ───────────────────────────────────────────────────
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final doc = await _firestore
        .collection('users')
        .doc(credential.user!.uid)
        .get();
    if (doc.exists) {
      final data = doc.data() ?? {};
      if (_isInactiveStatus(data['status'])) {
        await logout();
        throw FirebaseAuthException(
          code: 'user-disabled',
          message: 'Akun Anda telah dinonaktifkan.',
        );
      }
      currentUser.value = UserModel.fromFirestore(doc);
    }

    return credential;
  }

  // ─── Logout ──────────────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
    currentUser.value = null;
    _isLoggedIn.value = false;
  }

  // ─── Reset Password ──────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ─── Helper ──────────────────────────────────────────────────
  // BUGFIX: isLoggedIn sekarang membaca _isLoggedIn.value (reaktif untuk Obx)
  bool get isLoggedIn => _isLoggedIn.value;
  String? get uid => _auth.currentUser?.uid;

  bool _isInactiveStatus(dynamic status) {
    final value = '${status ?? 'active'}'.trim().toLowerCase();
    return value == 'inactive' ||
        value == 'nonactive' ||
        value == 'disabled' ||
        value == 'banned';
  }
}
