import 'package:cloud_firestore/cloud_firestore.dart';

class MateriHistoryModel {
  final String id;
  final String materiId;
  final String bahasa;
  final String name;
  final String description;
  final String image;
  final String imageUrl;
  final DateTime? lastReadAt;

  MateriHistoryModel({
    this.id = '',
    this.materiId = '',
    required this.bahasa,
    required this.name,
    required this.description,
    required this.image,
    this.imageUrl = '',
    this.lastReadAt,
  });

  factory MateriHistoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return MateriHistoryModel(
      id: doc.id,
      materiId:
          data['materiId'] ??
          data['id_materi'] ??
          data['id'] ??
          data['bahasa'] ??
          '',
      bahasa: data['bahasa'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      image: data['image'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      lastReadAt: (data['lastReadAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (materiId.isNotEmpty) 'materiId': materiId,
      if (materiId.isNotEmpty) 'id_materi': materiId,
      'bahasa': bahasa,
      'name': name,
      'description': description,
      'image': image,
      'imageUrl': imageUrl,
    };
  }
}
