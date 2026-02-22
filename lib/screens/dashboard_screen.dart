import 'package:flutter/material.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/services/order_service.dart';
import 'package:gestion_couture/services/payment_service.dart'; // For monthly revenue
// For active clients
import 'package:intl/intl.dart';
import 'package:gestion_couture/screens/order_form_screen.dart';
import 'package:gestion_couture/screens/client_form_screen.dart';
import 'package:gestion_couture/screens/catalog_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final OrderService _orderService = OrderService();
  final PaymentService _paymentService = PaymentService();
  // ClientService removed (unused)

  late Future<Map<OrderStatus, int>> _orderStatusCountsFuture;
  late Future<List<Order>> _upcomingDeliveriesFuture;
  late Future<double> _monthlyRevenueFuture;
  late Future<double> _totalRevenueFuture;
  late Future<double> _totalPendingFuture;
  // _activeClientsFuture removed (unused)

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  void _loadDashboardData() {
    setState(() {
      _orderStatusCountsFuture = _orderService.getOrderStatusCounts();
      _upcomingDeliveriesFuture = _orderService.getUpcomingDeliveries();
      _monthlyRevenueFuture = _getMonthlyRevenue();
      _totalRevenueFuture = _orderService.getTotalRevenue();
      _totalPendingFuture = _orderService.getTotalPendingPayments();
      // _activeClientsFuture removed
    });
  }

  Future<double> _getMonthlyRevenue() async {
    final now = DateTime.now();
    return await _paymentService.getTotalPaymentsForMonth(now.year, now.month);
  }

  // Active clients helper removed (unused)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Access Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderFormScreen()));
                      _loadDashboardData();
                    },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const FittedBox(child: Text('Commande')),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientFormScreen()));
                      _loadDashboardData();
                    },
                    icon: const Icon(Icons.person_add),
                    label: const FittedBox(child: Text('Client')),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogListScreen()));
                    },
                    icon: const Icon(Icons.book),
                    label: const FittedBox(child: Text('Catalogue')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Order Status Grid
            Text('Statut des Commandes', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            _buildOrderStatusGrid(),
            const SizedBox(height: 16),

            // Upcoming Deliveries
            Text('Prochaines Livraisons', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            _buildUpcomingDeliveriesSection(),
            const SizedBox(height: 16),

            // Monthly Revenue
            Text('Aperçu Financier', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            _buildMetricCard(
              title: 'Chiffre d\'Affaires Global',
              future: _totalRevenueFuture,
              builder: (revenue) => Text(
                NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA').format(revenue),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.blue),
              ),
            ),
            const SizedBox(height: 8),
            _buildMetricCard(
              title: 'Reste à encaisser (Argent dehors)',
              future: _totalPendingFuture,
              builder: (pending) => Text(
                NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA').format(pending),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.redAccent),
              ),
            ),
            const SizedBox(height: 8),
            _buildMetricCard(
              title: 'Encaissements du mois (${DateFormat('MMMM', 'fr').format(DateTime.now())})',
              future: _monthlyRevenueFuture,
              builder: (revenue) => Text(
                NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA').format(revenue),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderStatusGrid() {
    return FutureBuilder<Map<OrderStatus, int>>(
      future: _orderStatusCountsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Erreur: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('Aucune commande à afficher.');
        }

        final counts = snapshot.data!;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.5,
          ),
          itemCount: counts.length,
          itemBuilder: (context, index) {
            final status = counts.keys.elementAt(index);
            final count = counts[status]!;
            return Card(
              color: status.toColor().withAlpha((0.1 * 255).round()),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: status.toColor()),
                    ),
                    Text(
                      status.toLocalizedString(),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUpcomingDeliveriesSection() {
    return FutureBuilder<List<Order>>(
      future: _upcomingDeliveriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Erreur: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Card(
            child: ListTile(
              title: Text('Aucune livraison à venir.'),
            ),
          );
        }

        final orders = snapshot.data!;
        return Column(
          children: orders.map((order) {
            return Card(
              child: ListTile(
                leading: Icon(Icons.delivery_dining, color: order.status.toColor()),
                title: Text(order.outfitType),
                subtitle: Text('Livraison: ${DateFormat('EEE, dd MMM', 'fr').format(order.deliveryDate)}'),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required Future<dynamic> future,
    required Widget Function(dynamic data) builder,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            FutureBuilder<dynamic>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erreur: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                } else if (snapshot.hasData) {
                  return builder(snapshot.data);
                }
                return const Text('N/A');
              },
            ),
          ],
        ),
      ),
    );
  }
}

