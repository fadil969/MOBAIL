class BorderItemModel {
  final String id;
  final String name;
  final String assetPath;
  final int? price;
  final bool isOwned;
  final bool isLimited;
  final bool isSelected;
  final String? source;

  const BorderItemModel({
    required this.id,
    required this.name,
    required this.assetPath,
    this.price,
    this.isOwned = false,
    this.isLimited = false,
    this.isSelected = false,
    this.source,
  });

  BorderItemModel copyWith({
    String? id,
    String? name,
    String? assetPath,
    int? price,
    bool? isOwned,
    bool? isLimited,
    bool? isSelected,
    String? source,
  }) {
    return BorderItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      assetPath: assetPath ?? this.assetPath,
      price: price ?? this.price,
      isOwned: isOwned ?? this.isOwned,
      isLimited: isLimited ?? this.isLimited,
      isSelected: isSelected ?? this.isSelected,
      source: source ?? this.source,
    );
  }
}
