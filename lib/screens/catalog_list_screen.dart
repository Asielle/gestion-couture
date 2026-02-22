import 'package:flutter/material.dart';
import 'package:gestion_couture/models/clothing_model.dart';
import 'package:gestion_couture/services/clothing_model_service.dart';
import 'package:gestion_couture/screens/catalog_form_screen.dart';
import 'dart:io';

class CatalogListScreen extends StatefulWidget {
  final bool isSelectionMode;

  const CatalogListScreen({super.key, this.isSelectionMode = false});

  @override
  State<CatalogListScreen> createState() => _CatalogListScreenState();
}

class _CatalogListScreenState extends State<CatalogListScreen> with SingleTickerProviderStateMixin {
  final ClothingModelService _modelService = ClothingModelService();
  late Future<List<ClothingModel>> _modelsFuture;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadModels();
  }

  void _loadModels() {
    setState(() {
      _modelsFuture = _modelService.getModels();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue & Moodboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Inspirations', icon: Icon(Icons.lightbulb_outline)),
            Tab(text: 'Mes Créations', icon: Icon(Icons.auto_awesome)),
          ],
        ),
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

          final allModels = snapshot.data!;
          
          return TabBarView(
            controller: _tabController,
            children: [
              _buildModelGrid(allModels.where((m) => m.category == 'Inspiration').toList()),
              _buildModelGrid(allModels.where((m) => m.category == 'Création').toList()),
            ],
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
              child: const Icon(Icons.add_a_photo),
            ),
    );
  }

  Widget _buildModelGrid(List<ClothingModel> models) {
    if (models.isEmpty) {
      return const Center(child: Text('Aucun modèle dans cette catégorie.'));
    }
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
  }
}
