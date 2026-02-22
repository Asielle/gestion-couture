import 'package:flutter/material.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/services/order_service.dart';
import 'package:gestion_couture/screens/order_form_screen.dart';
import 'package:gestion_couture/screens/order_detail_screen.dart';
import 'package:intl/intl.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final OrderService _orderService = OrderService();
  late Future<List<Order>> _ordersFuture;
  OrderStatus? _selectedStatus; // For filtering
  final TextEditingController _searchController = TextEditingController();
  String? _searchTerm;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _searchController.addListener(() {
      if (_searchController.text != _searchTerm) {
        _loadOrders(searchTerm: _searchController.text);
      }
    });
  }

  void _loadOrders({OrderStatus? status, String? searchTerm}) {
    setState(() {
      _selectedStatus = status ?? _selectedStatus; // Keep current status if not explicitly changed
      _searchTerm = searchTerm ?? _searchTerm; // Keep current search term if not explicitly changed
      _ordersFuture = _orderService.getOrders(status: _selectedStatus, searchTerm: _searchTerm);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Commandes'),
        actions: [
          DropdownButton<OrderStatus>(
            value: _selectedStatus,
            hint: const Text('Filtrer par statut'),
            onChanged: (OrderStatus? newValue) {
              _loadOrders(status: newValue);
            },
            items: <DropdownMenuItem<OrderStatus>>[
              const DropdownMenuItem(
                value: null,
                child: Text('Toutes les commandes'),
              ),
              ...OrderStatus.values.map<DropdownMenuItem<OrderStatus>>((OrderStatus status) {
                return DropdownMenuItem<OrderStatus>(
                  value: status,
                  child: Text(status.toLocalizedString()),
                );
              }),
            ],
          ),
          const SizedBox(width: 16),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher par type de tenue ou description du modèle...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadOrders();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
              onChanged: (value) {
                // Already handled by listener in initState
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Order>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucune commande trouvée.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final order = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: order.status.toColor(),
                      child: Icon(
                        _getIconForOrderStatus(order.status),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(order.outfitType),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Statut: ${order.status.toLocalizedString()}'),
                        Text('Livraison: ${DateFormat('dd/MM/yyyy').format(order.deliveryDate)}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${order.totalAmount} FCFA', style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (order.remainingAmount > 0)
                          Text('Reste: ${order.remainingAmount} FCFA', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetailScreen(orderId: order.id!),
                        ),
                      );
                      _loadOrders(status: _selectedStatus, searchTerm: _searchTerm); // Reload list after return
                    },
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OrderFormScreen()),
          );
          _loadOrders(status: _selectedStatus, searchTerm: _searchTerm); // Reload list after return
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getIconForOrderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.waiting:
        return Icons.hourglass_empty;
      case OrderStatus.cutting:
        return Icons.content_cut;
      case OrderStatus.tailoring:
        return Icons.dry_cleaning;
      case OrderStatus.finishing:
        return Icons.auto_fix_high;
      case OrderStatus.ready:
        return Icons.check_circle_outline;
      case OrderStatus.delivered:
        return Icons.local_shipping;
    }
  }
}

