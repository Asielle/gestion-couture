import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/appointment.dart';
import 'package:gestion_couture/services/database_service.dart';

class AppointmentService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertAppointment(Appointment appointment) async {
    final db = await _databaseService.database;
    return await db.insert(
      'appointments',
      appointment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Appointment>> getAppointments({int? clientId, AppointmentType? type}) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps;

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (clientId != null) {
      whereClause = 'client_id = ?';
      whereArgs.add(clientId);
    }
    if (type != null) {
      if (whereClause != null) {
        whereClause += ' AND type = ?';
      } else {
        whereClause = 'type = ?';
      }
      whereArgs.add(type.name);
    }

    maps = await db.query(
      'appointments',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'appointment_date_time ASC',
    );

    return List.generate(maps.length, (i) {
      return Appointment.fromMap(maps[i]);
    });
  }

  Future<Appointment?> getAppointmentById(int id) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Appointment.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateAppointment(Appointment appointment) async {
    final db = await _databaseService.database;
    return await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

