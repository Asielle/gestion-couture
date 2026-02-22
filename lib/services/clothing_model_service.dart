import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/clothing_model.dart';
import 'package:gestion_couture/services/database_service.dart';

class ClothingModelService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertModel(ClothingModel model) async {
    final db = await _databaseService.database;
    return await db.insert(
      'clothing_models',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ClothingModel>> getModels() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clothing_models',
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) {
      return ClothingModel.fromMap(maps[i]);
    });
  }

  Future<int> updateModel(ClothingModel model) async {
    final db = await _databaseService.database;
    return await db.update(
      'clothing_models',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<int> deleteModel(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'clothing_models',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

