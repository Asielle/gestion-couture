import 'package:gestion_couture/models/stock.dart';
import 'package:gestion_couture/services/database_service.dart';

class StockService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertStockItem(StockItem item) async {
    final db = await _databaseService.database;
    return await db.insert('stocks', item.toMap());
  }

  Future<List<StockItem>> getStockItems() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query('stocks', orderBy: 'updated_at DESC');
    return List.generate(maps.length, (i) {
      return StockItem.fromMap(maps[i]);
    });
  }

  Future<int> updateStockItem(StockItem item) async {
    final db = await _databaseService.database;
    return await db.update(
      'stocks',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteStockItem(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'stocks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<StockItem?> getStockItemById(int id) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'stocks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return StockItem.fromMap(maps.first);
    }
    return null;
  }
}
