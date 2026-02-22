import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/client.dart';
import 'package:gestion_couture/services/database_service.dart';

class ClientService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertClient(Client client) async {
    final db = await _databaseService.database;
    return await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Client>> getClients({String? searchTerm}) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps;

    if (searchTerm != null && searchTerm.isNotEmpty) {
      maps = await db.query(
        'clients',
        where: 'name LIKE ? OR phone LIKE ?',
        whereArgs: ['%$searchTerm%', '%$searchTerm%'],
        orderBy: 'name ASC',
      );
    } else {
      maps = await db.query('clients', orderBy: 'name ASC');
    }

    return List.generate(maps.length, (i) {
      return Client.fromMap(maps[i]);
    });
  }

  Future<Client?> getClientById(int id) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Client.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateClient(Client client) async {
    final db = await _databaseService.database;
    return await db.update(
      'clients',
      client.toMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  Future<int> deleteClient(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

