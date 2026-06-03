import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/materi_model.dart';
import '../../../services/firestore_service.dart';

class MateriController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  // ── State ──────────────────────────────────────────────────────────────────
  final RxString selectedFilter = 'Semua'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  // TextEditingController untuk search bar agar bisa di-clear
  final TextEditingController searchController = TextEditingController();
  StreamSubscription<List<MateriModel>>? _materiSubscription;

  // ── Filter Chips Labels ────────────────────────────────────────────────────
  final List<String> filters = [
    'Semua',
    'Jawa',
    'Papua',
    'Kalimantan',
    'Sulawesi',
    'Sumatera',
  ];

  // ── Mapping filter chip → nilai pulau di data ──────────────────────────────
  // Jawa : Bahasa Jawa
  // Papua : Bahasa Dani
  // Kalimantan : Bahasa Banjar
  // Sulawesi : Bahasa Gorontalo, Bahasa Bugis
  // Sumatera : Bahasa Minangkabau
  final Map<String, String> filterToPulau = {
    'Jawa': 'Jawa',
    'Papua': 'Papua',
    'Kalimantan': 'Kalimantan',
    'Sulawesi': 'Sulawesi',
    'Sumatera': 'Sumatera',
  };

  final RxList<Map<String, String>> bahasaDaerahList =
      <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    listenMateri();
  }

  void listenMateri() {
    isLoading.value = true;
    _materiSubscription?.cancel();
    _materiSubscription = _firestoreService.materiStream().listen(
      (data) {
      bahasaDaerahList.assignAll(
        data
            .where((item) => item.status.toLowerCase() == 'published')
            .map(
              (item) => {
                'id': item.id,
                'name': item.name,
                'description': item.description,
                'image': item.image,
                'imageUrl': item.imageUrl,
                'bahasa': item.bahasa,
                'pulau': item.pulau,
              },
            )
            .toList(),
      );
      isLoading.value = false;
      },
      onError: (Object e, StackTrace stackTrace) {
        debugPrint('LOAD_MATERI_FIRESTORE_ERROR: $e');
        debugPrint('LOAD_MATERI_FIRESTORE_STACKTRACE: $stackTrace');
        isLoading.value = false;
      },
    );
  }

  Future<void> loadMateri() async {
    listenMateri();
  }

  // ── Computed: list setelah filter pulau + search query ────────────────────
  List<Map<String, String>> get filteredList {
    List<Map<String, String>> result = bahasaDaerahList.toList();

    // 1. Filter berdasarkan pulau
    if (selectedFilter.value != 'Semua') {
      final pulau = filterToPulau[selectedFilter.value] ?? selectedFilter.value;
      result = result.where((m) => m['pulau'] == pulau).toList();
    }

    // 2. Filter berdasarkan search query (case-insensitive)
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result
          .where(
            (m) =>
                (m['name'] ?? '').toLowerCase().contains(query) ||
                (m['description'] ?? '').toLowerCase().contains(query),
          )
          .toList();
    }

    return result;
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void goToDetail(
    String name,
    String description,
    String imagePath,
    String imageUrl,
  ) {
    final found = bahasaDaerahList.firstWhereOrNull((m) => m['name'] == name);
    final bahasa =
        found?['bahasa'] ?? name.toLowerCase().replaceAll('bahasa ', '');
    Get.toNamed(
      '/isi-materi',
      arguments: {
        'bahasa': bahasa,
        'name': name,
        'description': description,
        'image': imagePath,
        'imageUrl': imageUrl,
      },
    );
  }

  @override
  void onClose() {
    _materiSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
