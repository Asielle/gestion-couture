import 'package:flutter/material.dart';
import 'package:omega_clothing/models/client.dart';
import 'package:omega_clothing/models/order.dart';
import 'package:omega_clothing/models/payment.dart';
import 'package:omega_clothing/services/client_service.dart';
import 'package:omega_clothing/services/order_service.dart';
import 'package:omega_clothing/services/payment_service.dart';
import 'package:omega_clothing/screens/order_form_screen.dart';
import 'package:omega_clothing/screens/payment_form_screen.dart'; // Will create this next
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<Order?> _orderFuture;
  Client? _client;
  List<Payment> _payments = [];

  final OrderService _orderService = OrderService();
  final ClientService _clientService = ClientService();
  final PaymentService _paymentService = PaymentService();

  @override
  void initState() {
    super.initState();
    _loadOrderData();
  }

  Future<void> _loadOrderData() async {
    _orderFuture = _orderService.getOrderById(widget.orderId);
    final order = await _orderFuture;
    if (order != null) {
      _client = await _clientService.getClientById(order.clientId);
      _payments = await _paymentService.getPaymentsForOrder(order.id!);
    }
    if (mounted) {
      setState(() {}); // Trigger rebuild to show client and payments
    }
  }

  Future<void> _showDeleteConfirmationDialog(Order order) async {
    final bool? confirmed = await showDialog<bool>( // Capture the result of the dialog
      context: context, // Screen context
      barrierDismissible: false,
      builder: (BuildContext dialogContext) { // Dialog's context
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text('Voulez-vous vraiment supprimer la commande ${order.outfitType} du client ${_client?.name ?? 'Inconnu'}?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false); // Dismiss dialog, return false
              },
            ),
            TextButton(
              child: const Text('Supprimer'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true); // Dismiss dialog, return true
              },
            ),
          ],
        );
      },
    );

    if (confirmed == true) { // If user confirmed deletion
      await _orderService.deleteOrder(order.id!);
      if (!mounted) return; // Check if screen is still mounted before popping screen
      Navigator.of(context).pop(true); // Pop back to list, indicating a change
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la commande'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final order = await _orderFuture;
              if (order != null) {
                if (!mounted) return; // Add this line
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderFormScreen(order: order),
                  ),
                );
                _loadOrderData(); // Reload data after editing
              }
            },
          ),
          FutureBuilder<Order?>(
            future: _orderFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                return IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _showDeleteConfirmationDialog(snapshot.data!),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: FutureBuilder<Order?>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Commande non trouvée.'));
          } else {
            final order = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderInfoCard(order),
                  const SizedBox(height: 16.0),
                  _buildClientInfoCard(),
                  const SizedBox(height: 16.0),
                  _buildPaymentsSection(),
                ],
              ),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Add new payment
          if (!mounted) return; // Check if the widget is still mounted
          // ignore: use_build_context_synchronously
          await Navigator.of(context).push( // Explicitly use Navigator.of(context)
            MaterialPageRoute(builder: (ctx) => PaymentFormScreen(orderId: widget.orderId)),
          );
          _loadOrderData(); // Reload payments after adding new one
        },
        child: const Icon(Icons.attach_money), // Icon for payment
      ),
    );
  }

  Widget _buildOrderInfoCard(Order order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type de tenue: ${order.outfitType}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Description du modèle: ${order.modelDescription ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Date de commande: ${DateFormat('dd/MM/yyyy').format(order.orderDate)}'),
            Text('Date de livraison: ${DateFormat('dd/MM/yyyy').format(order.deliveryDate)}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Statut: ', style: Theme.of(context).textTheme.titleMedium),
                Chip(
                  label: Text(order.status.toLocalizedString()),
                  backgroundColor: order.status.toColor(),
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Montant total: ${order.totalAmount} FCFA', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Avance payée: ${order.advancePayment} FCFA'),
            Text('Reste à payer: ${order.remainingAmount} FCFA', style: TextStyle(color: order.remainingAmount > 0 ? Theme.of(context).colorScheme.error : Colors.green)),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfoCard() {
    if (_client == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Client non disponible.'),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client: ${_client!.name}', style: Theme.of(context).textTheme.titleMedium),
            Text('Téléphone: ${_client!.phone}'),
            // TODO: Add link to client details screen
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historique des paiements', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_payments.isEmpty)
              const Text('Aucun paiement enregistré pour cette commande.')
            else
              ..._payments.map((payment) {
                return ListTile(
                  title: Text('${payment.amount} FCFA'),
                  subtitle: Text('Le: ${DateFormat('dd/MM/yyyy HH:mm').format(payment.paymentDate)}'),
                  trailing: Text(payment.paymentMethod ?? 'N/A'),
                );
              }),
          ],
        ),
      ),
    );
  }
}
