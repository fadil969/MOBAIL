import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';

class RegisterController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmVisible = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool agreeTerms = false.obs;

  void togglePasswordVisibility() =>
      isPasswordVisible.value = !isPasswordVisible.value;

  void toggleConfirmVisibility() =>
      isConfirmVisible.value = !isConfirmVisible.value;

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Validasi
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _snackWarning('Semua field harus diisi');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      _snackWarning('Format email tidak valid');
      return;
    }
    if (password.length < 6) {
      _snackWarning('Kata sandi minimal 6 karakter');
      return;
    }
    if (password != confirmPassword) {
      _snackWarning('Konfirmasi kata sandi tidak cocok');
      return;
    }
    if (!agreeTerms.value) {
      _snackWarning('Anda harus menyetujui syarat & ketentuan');
      return;
    }

    isLoading.value = true;
    try {
      await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      Get.offAllNamed(Routes.HOME);
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        _authErrorMessage(e.code),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black87,
      );
    } catch (e) {
      // Tangkap error umum (misal: Firestore error, network error)
      Get.snackbar(
        'Registrasi Gagal',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.black87,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _snackWarning(String message) {
    Get.snackbar(
      'Perhatian',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.black87,
    );
  }

  String _authErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan login';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'weak-password':
        return 'Kata sandi terlalu lemah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti';
      default:
        return 'Registrasi gagal (${code}). Coba lagi nanti';
    }
  }

  void goToLogin() => Get.back();

  void openTerms() {
    // TODO: navigasi ke halaman syarat & ketentuan
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}