class ClothingModel {
  final int? id;
  final String name;
  final String? description;
  final String photoPath;
  final String category; // 'Création' or 'Inspiration'
  final DateTime createdAt;

  ClothingModel({
    this.id,
    required this.name,
    this.description,
    required this.photoPath,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'photo_path': photoPath,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static ClothingModel fromMap(Map<String, dynamic> map) {
    return ClothingModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      photoPath: map['photo_path'],
      category: map['category'] ?? 'Inspiration',
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
