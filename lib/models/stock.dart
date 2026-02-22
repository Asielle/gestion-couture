
class StockItem {
  final int? id;
  final String name;
  final String category; // Tissu, Fil, Bouton, etc.
  final double quantity;
  final String unit; // mètres, pièces, bobines
  final String? color;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  StockItem({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    this.color,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'color': color,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static StockItem fromMap(Map<String, dynamic> map) {
    return StockItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      quantity: map['quantity'],
      unit: map['unit'],
      color: map['color'],
      photoPath: map['photo_path'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  StockItem copyWith({
    int? id,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    String? color,
    String? photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StockItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      color: color ?? this.color,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
