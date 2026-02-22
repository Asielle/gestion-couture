import 'package:flutter/material.dart';
import 'package:gestion_couture/models/stock.dart';
import 'package:gestion_couture/services/stock_service.dart';
import 'package:gestion_couture/screens/stock_form_screen.dart';
import 'dart:io';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  final StockService _stockService = StockService();
  late Future<List<StockItem>> _stocksFuture;

  @override
  void initState() {
    super.initState();
    _refreshStocks();
  }

  void _refreshStocks() {
    setState(() {
      _stocksFuture = _stockService.getStockItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion du Stock'),
      ),
      body: FutureBuilder<List<StockItem>>(
        future: _stocksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun article en stock.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final item = snapshot.data![index];
                return ListTile(
                  leading: item.photoPath != null
                      ? CircleAvatar(backgroundImage: FileImage(File(item.photoPath!)))
                      : const CircleAvatar(child: Icon(Icons.inventory_2)),
                  title: Text(item.name),
                  subtitle: Text('${item.category} - ${item.quantity} ${item.unit}'),
                  trailing: Text(item.color ?? ''),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => StockFormScreen(item: item)),
                    );
                    _refreshStocks();
                  },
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
            MaterialPageRoute(builder: (context) => const StockFormScreen()),
          );
          _refreshStocks();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
