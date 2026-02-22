import 'package:flutter/material.dart';
import 'package:gestion_couture/models/stock.dart';
import 'package:gestion_couture/services/stock_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class StockFormScreen extends StatefulWidget {
  final StockItem? item;
  const StockFormScreen({super.key, this.item});

  @override
  State<StockFormScreen> createState() => _StockFormScreenState();
}

class _StockFormScreenState extends State<StockFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final StockService _stockService = StockService();

  late TextEditingController _nameController;
  late TextEditingController _quantityController;
  late TextEditingController _unitController;
  late TextEditingController _colorController;
  String _selectedCategory = 'Tissu';
  File? _imageFile;

  final List<String> _categories = ['Tissu', 'Fil', 'Bouton', 'Fermeture', 'Élastique', 'Autre'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _quantityController = TextEditingController(text: widget.item?.quantity.toString() ?? '0');
    _unitController = TextEditingController(text: widget.item?.unit ?? 'mètres');
    _colorController = TextEditingController(text: widget.item?.color ?? '');
    if (widget.item != null) {
      _selectedCategory = widget.item!.category;
      if (widget.item!.photoPath != null) {
        _imageFile = File(widget.item!.photoPath!);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final item = StockItem(
        id: widget.item?.id,
        name: _nameController.text,
        category: _selectedCategory,
        quantity: double.parse(_quantityController.text),
        unit: _unitController.text,
        color: _colorController.text.isEmpty ? null : _colorController.text,
        photoPath: _imageFile?.path,
        createdAt: widget.item?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.item == null) {
        await _stockService.insertStockItem(item);
      } else {
        await _stockService.updateStockItem(item);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Ajouter au Stock' : 'Modifier le Stock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : const Center(child: Icon(Icons.add_a_photo, size: 50)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Nom de l'article"),
                validator: (value) => value!.isEmpty ? 'Entrez un nom' : null,
              ),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
                decoration: const InputDecoration(labelText: 'Catégorie'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(labelText: 'Quantité'),
                      keyboardType: TextInputType.number,
                      validator: (value) => double.tryParse(value!) == null ? 'Nombre invalide' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(labelText: 'Unité (ex: mètres)'),
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _colorController,
                decoration: const InputDecoration(labelText: 'Couleur (optionnel)'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
