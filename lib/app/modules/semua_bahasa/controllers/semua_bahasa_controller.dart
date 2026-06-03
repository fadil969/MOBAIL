import 'package:get/get.dart';

class SemuaBahasaController extends GetxController {
  // Semua bahasa dari seluruh pulau, flat tanpa info pulau
  final List<Map<String, dynamic>> languages = [
    {'name': 'Bahasa Jawa',        'islandName': 'Pulau Jawa'},
    {'name': 'Bahasa Sunda',       'islandName': 'Pulau Jawa'},
    {'name': 'Bahasa Madura',      'islandName': 'Pulau Jawa'},
    {'name': 'Bahasa Betawi',      'islandName': 'Pulau Jawa'},
    {'name': 'Bahasa Melayu',      'islandName': 'Pulau Kalimantan'},
    {'name': 'Bahasa Banjar',      'islandName': 'Pulau Kalimantan'},
    {'name': 'Bahasa Lundayeh',    'islandName': 'Pulau Kalimantan'},
    {'name': 'Bahasa Ot Danum',    'islandName': 'Pulau Kalimantan'},
    {'name': 'Bahasa Minangkabau', 'islandName': 'Pulau Sumatera'},
    {'name': 'Bahasa Rejang',      'islandName': 'Pulau Sumatera'},
    {'name': 'Bahasa Lampung',     'islandName': 'Pulau Sumatera'},
    {'name': 'Bahasa Aceh',        'islandName': 'Pulau Sumatera'},
    {'name': 'Bahasa Asmat',       'islandName': 'Pulau Papua'},
    {'name': 'Bahasa Mee',         'islandName': 'Pulau Papua'},
    {'name': 'Bahasa Dani',        'islandName': 'Pulau Papua'},
    {'name': 'Bahasa Kamoro',      'islandName': 'Pulau Papua'},
    {'name': 'Bahasa Bugis',       'islandName': 'Pulau Sulawesi'},
    {'name': 'Bahasa Makassar',    'islandName': 'Pulau Sulawesi'},
    {'name': 'Bahasa Gorontalo',   'islandName': 'Pulau Sulawesi'},
    {'name': 'Bahasa Minahasa',    'islandName': 'Pulau Sulawesi'},
  ];

  // DIUBAH: sekarang menuju halaman Level terlebih dahulu
  void goToLevel(String languageName, String islandName) {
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
