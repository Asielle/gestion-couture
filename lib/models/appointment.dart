

enum AppointmentType {
  measurement, // prise de mesures
  fitting,     // essayage
  delivery,    // livraison
}

extension AppointmentTypeExtension on AppointmentType {
  String toLocalizedString() {
    switch (this) {
      case AppointmentType.measurement:
        return 'Prise de mesures';
      case AppointmentType.fitting:
        return 'Essayage';
      case AppointmentType.delivery:
        return 'Livraison';
    }
  }
}

class Appointment {
  final int? id;
  final int clientId;
  final int? measurementId; // NEW FIELD
  final AppointmentType type;
  final DateTime appointmentDateTime;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    this.id,
    required this.clientId,
    this.measurementId, // Include in constructor
    required this.type,
    required this.appointmentDateTime,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'measurement_id': measurementId, // Include in toMap
      'type': type.name, // Store enum as string
      'appointment_date_time': appointmentDateTime.toIso8601String(),
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Appointment fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      clientId: map['client_id'],
      measurementId: map['measurement_id'], // Include in fromMap
      type: AppointmentType.values.firstWhere((e) => e.name == map['type']),
      appointmentDateTime: DateTime.parse(map['appointment_date_time']),
      note: map['note'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Appointment copyWith({
    int? id,
    int? clientId,
    int? measurementId, // Include in copyWith
    AppointmentType? type,
    DateTime? appointmentDateTime,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      measurementId: measurementId ?? this.measurementId, // Handle in copyWith
      type: type ?? this.type,
      appointmentDateTime: appointmentDateTime ?? this.appointmentDateTime,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
