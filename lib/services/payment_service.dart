import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/payment.dart';
import 'package:gestion_couture/services/database_service.dart';

class PaymentService {
  final DatabaseService _databaseService = DatabaseService();

  Future<int> insertPayment(Payment payment) async {
    final db = await _databaseService.database;
    return await db.insert(
      'payments',
      payment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Payment>> getPaymentsForOrder(int orderId) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'payment_date DESC',
    );
    return List.generate(maps.length, (i) {
      return Payment.fromMap(maps[i]);
    });
  }

  Future<Payment?> getPaymentById(int id) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Payment.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updatePayment(Payment payment) async {
    final db = await _databaseService.database;
    return await db.update(
      'payments',
      payment.toMap(),
      where: 'id = ?',
      whereArgs: [payment.id],
    );
  }

  Future<int> deletePayment(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTotalPaymentsForMonth(int year, int month) async {
    final db = await _databaseService.database;
    final startOfMonth = DateTime(year, month, 1).toIso8601String();
    // Calculate the last day of the current month by getting the first day of the next month and subtracting one day.
    final endOfMonth = DateTime(year, month + 1, 1).subtract(const Duration(days: 1)).toIso8601String(); 

    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM payments
      WHERE payment_date BETWEEN ? AND ?
    ''', [startOfMonth, endOfMonth]);

    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as double;
    }
    return 0.0;
  }
}

