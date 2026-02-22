import 'package:flutter/material.dart';
import 'package:gestion_couture/models/clothing_model.dart';
import 'package:gestion_couture/services/clothing_model_service.dart';
// ignore_for_file: use_build_context_synchronously
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CatalogFormScreen extends StatefulWidget {
  final ClothingModel? model; // Optional model for editing

  const CatalogFormScreen({super.key, this.model});

  @override
  State<CatalogFormScreen> createState() => _CatalogFormScreenState();
}

class _CatalogFormScreenState extends State<CatalogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ClothingModelService _modelService = ClothingModelService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCategory = 'Inspiration';

  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.model != null) {
      _nameController.text = widget.model!.name;
      _descriptionController.text = widget.model!.description ?? '';
      _selectedCategory = widget.model!.category;
      _pickedImage = File(widget.model!.photoPath);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveModel() async {
    if (_formKey.currentState!.validate()) {
      if (_pickedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner une photo pour le modèle.')),
        );
        return;
      }

      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      final now = DateTime.now();
      final model = ClothingModel(
        id: widget.model?.id,
        name: _nameController.text,
        description: _descriptionController.text,
        photoPath: _pickedImage!.path,
        category: _selectedCategory,
        createdAt: widget.model?.createdAt ?? now,
      );

      if (widget.model == null) {
        await _modelService.insertModel(model);
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Modèle ajouté avec succès!')),
        );
      } else {
        await _modelService.updateModel(model);
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Modèle mis à jour avec succès!')),
        );
      }
      if (mounted) {
        navigator.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.model == null ? 'Ajouter un modèle' : 'Modifier le modèle'),
        actions: [
          if (widget.model != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirmer la suppression'),
                    content: const Text('Voulez-vous vraiment supprimer ce modèle?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Supprimer'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  final navigator = Navigator.of(context);
                  await _modelService.deleteModel(widget.model!.id!);
                  if (!mounted) return;
                  navigator.pop();
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Type de modèle',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Inspiration', child: Text('Inspiration (Internet / Magazine)')),
                  DropdownMenuItem(value: 'Création', child: Text('Ma Création (Fait par moi)')),
                ],
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du modèle',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom pour le modèle.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnel)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16.0),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: _pickedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.file(_pickedImage!, fit: BoxFit.cover),
                      )
                    : const Center(child: Text('Aucune photo sélectionnée')),
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Prendre une photo'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choisir une photo'),
                  ),
                ],
              ),
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _saveModel,
                child: Text(widget.model == null ? 'Ajouter le modèle' : 'Mettre à jour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

