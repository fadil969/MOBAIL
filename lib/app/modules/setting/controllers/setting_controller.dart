import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../routes/app_pages.dart';

class SettingController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final RxBool musikEnabled = true.obs;

  final Rx<DateTime> tanggalLahir = DateTime(2025, 9, 21).obs;

  String get bergabungFormatted {
    final formatted = _authService.currentUser.value?.joinDateFormatted ?? '-';
    return formatted.replaceFirst('Bergabung ', '');
  }

  String get tanggalLahirFormatted {
    const bulan = [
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
    return '${tanggalLahir.value.day} ${bulan[tanggalLahir.value.month]} ${tanggalLahir.value.year}';
  }

  void toggleMusik(bool value) {
    musikEnabled.value = value;
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tanggalLahir.value,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) {
      tanggalLahir.value = picked;
    }
  }

  void goToBahasa() {
    // TODO: navigasi ke halaman pilihan bahasa
  }

  void goToHubungiKami() {
    // TODO: navigasi ke halaman hubungi kami
  }

  Future<void> logout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Keluar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  void goBack() => Get.back();
}
