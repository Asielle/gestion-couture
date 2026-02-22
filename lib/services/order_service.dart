import 'package:sqflite/sqflite.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/services/database_service.dart';
import 'package:gestion_couture/services/notification_service.dart';
import 'package:gestion_couture/services/client_service.dart';

class OrderService {
  final DatabaseService _databaseService = DatabaseService();
  final NotificationService _notificationService = NotificationService();
  final ClientService _clientService = ClientService();

  Future<int> insertOrder(Order order) async {
    final db = await _databaseService.database;
    final id = await db.insert(
      'orders',
      order.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Schedule notification for delivery
    if (order.deliveryDate.isAfter(DateTime.now()) && order.status != OrderStatus.delivered) {
      final client = await _clientService.getClientById(order.clientId);
      if (client != null) {
        _notificationService.scheduleNotification(
          id,
          'Livraison en attente: ${order.outfitType}',
          'La commande de ${client.name} est prévue pour le ${order.deliveryDate.day}/${order.deliveryDate.month}.',
          order.deliveryDate.subtract(const Duration(hours: 9)), // 9 hours before delivery date
          'order_delivery_$id',
        );
      }
    }

    return id;
  }

  Future<List<Order>> getOrders({int? clientId, OrderStatus? status, String? searchTerm}) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps;

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (clientId != null) {
      whereClause = 'client_id = ?';
      whereArgs.add(clientId);
    }
    if (status != null) {
      if (whereClause != null) {
        whereClause += ' AND status = ?';
      } else {
        whereClause = 'status = ?';
      }
      whereArgs.add(status.name);
    }
    if (searchTerm != null && searchTerm.isNotEmpty) {
      final searchCondition = '(outfit_type LIKE ? OR model_description LIKE ?)';
      if (whereClause != null) {
        whereClause += ' AND $searchCondition';
      } else {
        whereClause = searchCondition;
      }
      whereArgs.add('%$searchTerm%');
      whereArgs.add('%$searchTerm%');
    }

    maps = await db.query(
      'orders',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'order_date DESC',
    );

    return List.generate(maps.length, (i) {
      return Order.fromMap(maps[i]);
    });
  }

  Future<Order?> getOrderById(int id) async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Order.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateOrder(Order order) async {
    final db = await _databaseService.database;
    final rowsAffected = await db.update(
      'orders',
      order.toMap(),
      where: 'id = ?',
      whereArgs: [order.id],
    );

    if (order.id != null) {
      // Cancel any existing notification for this order
      await _notificationService.cancelNotification(order.id!);

      // If order is not delivered and delivery date is in the future, schedule a new notification
      if (order.status != OrderStatus.delivered && order.deliveryDate.isAfter(DateTime.now())) {
        final client = await _clientService.getClientById(order.clientId);
        if (client != null) {
          _notificationService.scheduleNotification(
            order.id!,
            'Livraison mise à jour: ${order.outfitType}',
            'La commande de ${client.name} est maintenant prévue pour le ${order.deliveryDate.day}/${order.deliveryDate.month}.',
            order.deliveryDate.subtract(const Duration(hours: 9)), // 9 hours before delivery date
            'order_delivery_${order.id}',
          );
        }
      }
    }
    return rowsAffected;
  }

  Future<int> deleteOrder(int id) async {
    final db = await _databaseService.database;
    final rowsAffected = await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
    // Cancel any scheduled notification for this order
    await _notificationService.cancelNotification(id);
    return rowsAffected;
  }

  Future<List<Order>> getOverdueOrders() async {
    final db = await _databaseService.database;
    final now = DateTime.now().toIso8601String();
    List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'delivery_date < ? AND status != ? AND status != ?',
      whereArgs: [now, OrderStatus.delivered.name, OrderStatus.ready.name], // Considered overdue if not delivered or ready
      orderBy: 'delivery_date ASC',
    );
    return List.generate(maps.length, (i) {
      return Order.fromMap(maps[i]);
    });
  }

  Future<List<Order>> getPendingOrders() async {
    final db = await _databaseService.database;
    List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'status NOT IN (?, ?)',
      whereArgs: [OrderStatus.delivered.name, OrderStatus.ready.name],
      orderBy: 'delivery_date ASC',
    );
    return List.generate(maps.length, (i) {
      return Order.fromMap(maps[i]);
    });
  }

  Future<double> getTotalRevenue() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('SELECT SUM(total_amount) as total FROM orders');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalPendingPayments() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('SELECT SUM(remaining_amount) as total FROM orders');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<Map<int, int>> getOrdersCountPerClient() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT client_id, COUNT(id) as order_count
      FROM orders
      GROUP BY client_id
      ORDER BY order_count DESC
    ''');

    Map<int, int> clientOrderCounts = {};
    for (var row in result) {
      clientOrderCounts[row['client_id'] as int] = row['order_count'] as int;
    }
    return clientOrderCounts;
  }

  Future<Map<OrderStatus, int>> getOrderStatusCounts() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT status, COUNT(id) as count
      FROM orders
      GROUP BY status
    ''');

    Map<OrderStatus, int> statusCounts = {};
    for (var status in OrderStatus.values) {
      statusCounts[status] = 0; // Initialize all with 0
    }

    for (var row in result) {
      final status = OrderStatus.values.firstWhere((e) => e.name == row['status']);
      statusCounts[status] = row['count'] as int;
    }
    return statusCounts;
  }

  Future<List<Order>> getUpcomingDeliveries({int limit = 3}) async {
    final db = await _databaseService.database;
    final now = DateTime.now().toIso8601String();
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'delivery_date >= ? AND status != ?',
      whereArgs: [now, OrderStatus.delivered.name],
      orderBy: 'delivery_date ASC',
      limit: limit,
    );
    return List.generate(maps.length, (i) {
      return Order.fromMap(maps[i]);
    });
  }
}

