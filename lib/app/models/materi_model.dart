import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Materi ────────────────────────────────────────────────────
class MateriModel {
  final String id;
  final String bahasa;
  final String name;
  final String description;
  final String image;
  final String imageUrl;
  final String pulau;
  final String status;
  final List<MateriKonten> konten;

  MateriModel({
    required this.id,
    required this.bahasa,
    required this.name,
    required this.description,
    required this.image,
    this.imageUrl = '',
    required this.pulau,
    this.status = 'published',
    this.konten = const [],
  });

  factory MateriModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final kontenRaw = data['konten'] as List<dynamic>? ?? [];
    return MateriModel(
      id: doc.id,
      bahasa: data['bahasa'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      image: data['image'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      pulau: data['pulau'] ?? '',
      status: data['status'] ?? 'published',
      konten: kontenRaw
          .map((k) => MateriKonten.fromMap(k as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bahasa': bahasa,
      'name': name,
      'description': description,
      'image': image,
      'imageUrl': imageUrl,
      'pulau': pulau,
      'status': status,
      'konten': konten.map((k) => k.toMap()).toList(),
    };
  }
}

/// Konten materi: bisa berupa teks, tabel kosakata, contoh kalimat, dsb.
class MateriKonten {
  final String tipe; // 'teks' | 'kosakata' | 'kalimat'
  final String judul;
  final String? teks;
  final List<Map<String, String>>? items; // untuk kosakata/kalimat

  MateriKonten({
    required this.tipe,
    required this.judul,
    this.teks,
    this.items,
  });

  factory MateriKonten.fromMap(Map<String, dynamic> map) {
    return MateriKonten(
      tipe: map['tipe'] ?? 'teks',
      judul: map['judul'] ?? '',
      teks: map['teks'],
      items: (map['items'] as List<dynamic>?)
          ?.map((e) => Map<String, String>.from(e as Map))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tipe': tipe,
      'judul': judul,
      if (teks != null) 'teks': teks,
      if (items != null) 'items': items,
    };
  }
}
