

class Measurement {
  final int? id;
  final int clientId;
  final double? shoulders;
  final double? chest;
  final double? sleeves;
  final double? length;
  final double? waist;
  final double? hips;
  final double? thigh;
  final double? pantLength;
  final double? armCircumference;
  final double cost;
  final DateTime takenAt;
  final String? stylistNote;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Measurement({
    this.id,
    required this.clientId,
    this.shoulders,
    this.chest,
    this.sleeves,
    this.length,
    this.waist,
    this.hips,
    this.thigh,
    this.pantLength,
    this.armCircumference,
    required this.cost,
    required this.takenAt,
    this.stylistNote,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'shoulders': shoulders,
      'chest': chest,
      'sleeves': sleeves,
      'length': length,
      'waist': waist,
      'hips': hips,
      'thigh': thigh,
      'pant_length': pantLength,
      'arm_circumference': armCircumference,
      'cost': cost,
      'taken_at': takenAt.toIso8601String(),
      'stylist_note': stylistNote,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Measurement fromMap(Map<String, dynamic> map) {
    return Measurement(
      id: map['id'],
      clientId: map['client_id'],
      shoulders: map['shoulders'],
      chest: map['chest'],
      sleeves: map['sleeves'],
      length: map['length'],
      waist: map['waist'],
      hips: map['hips'],
      thigh: map['thigh'],
      pantLength: map['pant_length'],
      armCircumference: map['arm_circumference'],
      cost: map['cost'],
      takenAt: DateTime.parse(map['taken_at']),
      stylistNote: map['stylist_note'],
      photoPath: map['photo_path'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Measurement copyWith({
    int? id,
    int? clientId,
    double? shoulders,
    double? chest,
    double? sleeves,
    double? length,
    double? waist,
    double? hips,
    double? thigh,
    double? pantLength,
    double? armCircumference,
    double? cost,
    DateTime? takenAt,
    String? stylistNote,
    String? photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Measurement(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      shoulders: shoulders ?? this.shoulders,
      chest: chest ?? this.chest,
      sleeves: sleeves ?? this.sleeves,
      length: length ?? this.length,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      thigh: thigh ?? this.thigh,
      pantLength: pantLength ?? this.pantLength,
      armCircumference: armCircumference ?? this.armCircumference,
      cost: cost ?? this.cost,
      takenAt: takenAt ?? this.takenAt,
      stylistNote: stylistNote ?? this.stylistNote,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
