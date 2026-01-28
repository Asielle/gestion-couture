import 'package:flutter/material.dart';
import 'package:omega_clothing/models/clothing_model.dart';
import 'package:omega_clothing/services/clothing_model_service.dart';
import 'package:omega_clothing/screens/catalog_form_screen.dart';
import 'dart:io';

class CatalogListScreen extends StatefulWidget {
  final bool isSelectionMode;

  const CatalogListScreen({super.key, this.isSelectionMode = false});

  @override
  State<CatalogListScreen> createState() => _CatalogListScreenState();
}

class _CatalogListScreenState extends State<CatalogListScreen> {
  final ClothingModelService _modelService = ClothingModelService();
  late Future<List<ClothingModel>> _modelsFuture;

  @override
  void initState() {
    super.initState();
    _loadModels();
  }

  void _loadModels() {
    setState(() {
      _modelsFuture = _modelService.getModels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue de Modèles'),
      ),
      body: FutureBuilder<List<ClothingModel>>(
        future: _modelsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun modèle dans le catalogue.'));
          }

          final models = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: 0.8,
            ),
            itemCount: models.length,
            itemBuilder: (context, index) {
              final model = models[index];
              return InkWell(
                onTap: () async {
                  if (widget.isSelectionMode) {
                    Navigator.pop(context, model);
                  } else {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CatalogFormScreen(model: model),
                      ),
                    );
                    _loadModels();
                  }
                },
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.file(
                          File(model.photoPath),
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          model.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: widget.isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CatalogFormScreen(),
                  ),
                );
                _loadModels();
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
