import 'package:get/get.dart';

class PilihanKuisController extends GetxController {
  late final String islandName;

  @override
  void onInit() {
    super.onInit();
    islandName = Get.arguments?['islandName'] ?? 'Pulau Jawa';
  }

  List<Map<String, dynamic>> get languages {
    switch (islandName) {
      case 'Pulau Jawa':
        return [
          {'name': 'Bahasa Jawa'},
          {'name': 'Bahasa Sunda'},
          {'name': 'Bahasa Madura'},
          {'name': 'Bahasa Betawi'},
        ];
      case 'Pulau Kalimantan':
        return [
          {'name': 'Bahasa Melayu'},
          {'name': 'Bahasa Banjar'},
          {'name': 'Bahasa Lundayeh'},
          {'name': 'Bahasa Ot Danum'},
        ];
      case 'Pulau Sumatera':
        return [
          {'name': 'Bahasa Minangkabau'},
          {'name': 'Bahasa Rejang'},
          {'name': 'Bahasa Lampung'},
          {'name': 'Bahasa Aceh'},
        ];
      case 'Pulau Papua':
        return [
          {'name': 'Bahasa Asmat'},
          {'name': 'Bahasa Mee'},
          {'name': 'Bahasa Dani'},
          {'name': 'Bahasa Kamoro'},
        ];
      case 'Pulau Sulawesi':
        return [
          {'name': 'Bahasa Bugis'},
          {'name': 'Bahasa Makassar'},
          {'name': 'Bahasa Gorontalo'},
          {'name': 'Bahasa Minahasa'},
        ];
      default:
        return [
          {'name': 'Bahasa Daerah'},
        ];
    }
  }

  String get imagePath {
    switch (islandName) {
      case 'Pulau Jawa':
        return 'gambar/Home/Jawak.jpg';
      case 'Pulau Kalimantan':
        return 'gambar/Home/Kalimantan.jpg';
      case 'Pulau Sumatera':
        return 'gambar/Home/Sumatra.jpg';
      case 'Pulau Papua':
        return 'gambar/Home/Papua.jpg';
      case 'Pulau Sulawesi':
        return 'gambar/Home/Sulawesi.jpg';
      default:
        return 'gambar/Home/Jawak.jpg';
    }
  }

  // DIUBAH: sekarang menuju halaman Level terlebih dahulu
  void goToLevel(String languageName) {
    Get.toNamed(
      '/level',
      arguments: {
        'languageName': languageName,
        'islandName': islandName,
      },
    );
  }

  void goBack() => Get.back();
}
