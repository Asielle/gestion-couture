import 'package:flutter/material.dart';
import 'package:gestion_couture/models/payment.dart';
import 'package:gestion_couture/services/payment_service.dart';
import 'package:intl/intl.dart';

class PaymentFormScreen extends StatefulWidget {
  final int orderId;

  const PaymentFormScreen({super.key, required this.orderId});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PaymentService _paymentService = PaymentService();

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _paymentMethodController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DateTime _selectedPaymentDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _paymentMethodController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedPaymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedPaymentDate) {
      setState(() {
        _selectedPaymentDate = picked;
      });
    }
  }

  Future<void> _savePayment() async {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final payment = Payment(
        orderId: widget.orderId,
        amount: double.parse(_amountController.text),
        paymentDate: _selectedPaymentDate,
        paymentMethod: _paymentMethodController.text.isEmpty ? null : _paymentMethodController.text,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        createdAt: now,
        updatedAt: now,
      );

      await _paymentService.insertPayment(payment);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paiement enregistré avec succès!')),
      );
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer un paiement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Montant (FCFA)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty || double.tryParse(value) == null) {
                    return 'Veuillez entrer un montant valide.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Date du paiement: ${DateFormat('dd/MM/yyyy').format(_selectedPaymentDate)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Choisir la date'),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _paymentMethodController,
                decoration: const InputDecoration(
                  labelText: 'Méthode de paiement (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (optionnel)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _savePayment,
                child: const Text('Enregistrer le paiement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

