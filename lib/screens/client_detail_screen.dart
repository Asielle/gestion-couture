import 'package:flutter/material.dart';
import 'package:gestion_couture/models/client.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/models/payment.dart';
import 'package:gestion_couture/services/client_service.dart';
import 'package:gestion_couture/services/measurement_service.dart';
import 'package:gestion_couture/services/order_service.dart';
import 'package:gestion_couture/services/payment_service.dart';
import 'package:gestion_couture/screens/measurement_form_screen.dart';
import 'package:intl/intl.dart';

class ClientDetailScreen extends StatefulWidget {
  final int clientId;

  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> with SingleTickerProviderStateMixin {
  late Future<Client?> _clientFuture;
  late Future<List<Measurement>> _measurementsFuture;
  late Future<List<Order>> _ordersFuture;
  late Future<List<Payment>> _paymentsFuture;

  late TabController _tabController;

  final ClientService _clientService = ClientService();
  final MeasurementService _measurementService = MeasurementService();
  final OrderService _orderService = OrderService();
  final PaymentService _paymentService = PaymentService();

  int _currentTabIndex = 0; // To track current tab index

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // For Measurements, Orders, Payments
    _tabController.addListener(_handleTabSelection); // Listen to tab changes
    _loadClientData();
  }

  void _handleTabSelection() {
    setState(() {
      _currentTabIndex = _tabController.index;
    });
  }

  void _loadClientData() {
    setState(() {
      _clientFuture = _clientService.getClientById(widget.clientId);
      _measurementsFuture = _measurementService.getMeasurementsForClient(widget.clientId);
      _ordersFuture = _orderService.getOrders(clientId: widget.clientId);
      _paymentsFuture = _loadPaymentsForClientOrders();
    });
  }

  Future<List<Payment>> _loadPaymentsForClientOrders() async {
    final orders = await _orderService.getOrders(clientId: widget.clientId);
    List<Payment> allPayments = [];
    for (var order in orders) {
      final payments = await _paymentService.getPaymentsForOrder(order.id!);
      allPayments.addAll(payments);
    }
    // Sort payments by date, newest first
    allPayments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
    return allPayments;
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<Client?>(
          future: _clientFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
              return Text(snapshot.data!.name);
            }
            return const Text('Détails du client');
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Mesures'),
            Tab(text: 'Commandes'),
            Tab(text: 'Paiements'),
          ],
        ),
      ),
      body: FutureBuilder<Client?>(
        future: _clientFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Client non trouvé.'));
          } else {
            final client = snapshot.data!;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nom: ${client.name}', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Téléphone: ${client.phone}', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text('Créé le: ${DateFormat('dd/MM/yyyy HH:mm').format(client.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                          Text('Mis à jour le: ${DateFormat('dd/MM/yyyy HH:mm').format(client.updatedAt)}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMeasurementsList(),
                      _buildOrdersList(),
                      _buildPaymentsList(),
                    ],
                  ),
                ),
              ],
            );
          }
        },
      ),
      floatingActionButton: _currentTabIndex == 0 // Show FAB only on Measurements tab
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MeasurementFormScreen(clientId: widget.clientId),
                  ),
                );
                _loadClientData(); // Reload all data after return
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildMeasurementsList() {
    return FutureBuilder<List<Measurement>>(
      future: _measurementsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur lors du chargement des mesures: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Aucune mesure pour ce client.'));
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final measurement = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: ListTile(
                  title: Text('Mesure du ${DateFormat('dd/MM/yyyy').format(measurement.takenAt)}'),
                  subtitle: Text('Coût: ${measurement.cost} FCFA'),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MeasurementFormScreen(
                          clientId: widget.clientId,
                          measurement: measurement,
                        ),
                      ),
                    );
                    _loadClientData(); // Reload all data after return
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MeasurementFormScreen(
                            clientId: widget.clientId,
                            measurement: measurement,
                          ),
                        ),
                      );
                      _loadClientData(); // Reload all data after return
                    },
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildOrdersList() {
    return FutureBuilder<List<Order>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur lors du chargement des commandes: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Aucune commande pour ce client.'));
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: ListTile(
                  title: Text('${order.outfitType} - ${order.status.toLocalizedString()}'),
                  subtitle: Text('Livraison: ${DateFormat('dd/MM/yyyy').format(order.deliveryDate)}'),
                  trailing: Text('${order.totalAmount} FCFA'),
                  // TODO: Navigate to OrderDetailScreen
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildPaymentsList() {
    return FutureBuilder<List<Payment>>(
      future: _paymentsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur lors du chargement des paiements: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Aucun paiement pour ce client.'));
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final payment = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: ListTile(
                  title: Text('Paiement de ${payment.amount} FCFA'),
                  subtitle: Text('Le: ${DateFormat('dd/MM/yyyy').format(payment.paymentDate)}'),
                  trailing: Text(payment.paymentMethod ?? 'N/A'),
                  // TODO: Navigate to PaymentDetail/OrderDetail
                ),
              );
            },
          );
        }
      },
    );
  }
}
