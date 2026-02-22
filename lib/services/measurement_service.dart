import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/services/database_service.dart';

class MeasurementService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertMeasurement(Measurement measurement) async {
    final db = await _databaseService.database;
    return await db.insert(
      'measurements',
      measurement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Measurement>> getMeasurementsForClient(int clientId) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'measurements',
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'taken_at DESC', // Latest measurements first
    );
    return List.generate(maps.length, (i) {
      return Measurement.fromMap(maps[i]);
    });
  }

  Future<Measurement?> getMeasurementById(int id) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'measurements',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Measurement.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMeasurement(Measurement measurement) async {
    final db = await _databaseService.database;
    return await db.update(
      'measurements',
      measurement.toMap(),
      where: 'id = ?',
      whereArgs: [measurement.id],
    );
  }

  Future<int> deleteMeasurement(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'measurements',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

