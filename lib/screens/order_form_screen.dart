import 'package:flutter/material.dart';
import 'package:gestion_couture/models/client.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/models/clothing_model.dart';
import 'package:gestion_couture/services/client_service.dart';
import 'package:gestion_couture/services/order_service.dart';
import 'package:gestion_couture/services/measurement_service.dart';
import 'package:gestion_couture/screens/catalog_list_screen.dart';
import 'package:gestion_couture/screens/measurement_form_screen.dart'; // Import MeasurementFormScreen
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
 
import 'dart:io';

class OrderFormScreen extends StatefulWidget {
  final Order? order; // Optional order for editing

  const OrderFormScreen({super.key, this.order});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final OrderService _orderService = OrderService();
  final ClientService _clientService = ClientService();
  final MeasurementService _measurementService = MeasurementService();

  // Controllers for form fields
  final TextEditingController _outfitTypeController = TextEditingController();
  final TextEditingController _modelDescriptionController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _advancePaymentController = TextEditingController();

  Client? _selectedClient;
  Measurement? _selectedMeasurement;
  List<Measurement> _measurements = [];
  DateTime _orderDate = DateTime.now();
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7)); // Default 1 week delivery
  OrderStatus _selectedStatus = OrderStatus.waiting;

  final ImagePicker _picker = ImagePicker();
  File? _modelPhoto;
  File? _fabricPhoto;

  List<Client> _clients = [];
  bool _isLoadingClients = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
    if (widget.order != null) {
      // Initialize form with existing order data
      _outfitTypeController.text = widget.order!.outfitType;
      _modelDescriptionController.text = widget.order!.modelDescription ?? '';
      _orderDate = widget.order!.orderDate;
      _deliveryDate = widget.order!.deliveryDate;
      _selectedStatus = widget.order!.status;
      _totalAmountController.text = widget.order!.totalAmount.toString();
      _advancePaymentController.text = widget.order!.advancePayment.toString();
      if (widget.order!.modelPhotoPath != null) {
        _modelPhoto = File(widget.order!.modelPhotoPath!);
      }
      if (widget.order!.fabricPhotoPath != null) {
        _fabricPhoto = File(widget.order!.fabricPhotoPath!);
      }
      _loadSelectedClient(widget.order!.clientId);
      _loadMeasurementsForClient(widget.order!.clientId, initialMeasurementId: widget.order!.measurementId);
    }
  }

  Future<void> _loadMeasurementsForClient(int clientId, {int? initialMeasurementId}) async {
    _measurements = await _measurementService.getMeasurementsForClient(clientId);
    setState(() {
      if (_measurements.isNotEmpty) {
        if (initialMeasurementId != null) {
          _selectedMeasurement = _measurements.firstWhere((m) => m.id == initialMeasurementId, orElse: () => _measurements.first);
        } else {
          _selectedMeasurement = _measurements.first; // Default to the latest measurement
        }
      } else {
        _selectedMeasurement = null;
      }
    });
  }

  Future<void> _loadClients() async {
    _clients = await _clientService.getClients();
    setState(() {
      _isLoadingClients = false;
      if (_clients.isEmpty) {
        _selectedClient = null;
      } else if (widget.order != null) {
        // Ensure _selectedClient is still valid after clients are loaded
        if (!_clients.any((client) => client.id == widget.order!.clientId)) {
          _selectedClient = null;
        } else {
          _selectedClient = _clients.firstWhere((client) => client.id == widget.order!.clientId);
        }
      }
    });
  }

  Future<void> _loadSelectedClient(int clientId) async {
    final client = await _clientService.getClientById(clientId);
    setState(() {
      _selectedClient = client;
    });
  }

  @override
  void dispose() {
    _outfitTypeController.dispose();
    _modelDescriptionController.dispose();
    _totalAmountController.dispose();
    _advancePaymentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, {required bool isOrderDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isOrderDate ? _orderDate : _deliveryDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isOrderDate) {
          _orderDate = picked;
        } else {
          _deliveryDate = picked;
        }
      });
    }
  }

  Future<void> _pickImage(ImageSource source, Function(File) onImagePicked) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        onImagePicked(File(pickedFile.path));
      });
    }
  }

  Widget _buildPhotoPicker({
    required String title,
    required File? imageFile,
    required VoidCallback onPickFromGallery,
    required VoidCallback onPickFromCamera,
    VoidCallback? onPickFromCatalog,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8.0),
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: imageFile != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.file(imageFile, fit: BoxFit.cover),
                )
              : const Center(child: Text('Aucune photo')),
        ),
        const SizedBox(height: 8.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: onPickFromCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Caméra'),
            ),
            ElevatedButton.icon(
              onPressed: onPickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Galerie'),
            ),
            if (onPickFromCatalog != null)
              ElevatedButton.icon(
                onPressed: onPickFromCatalog,
                icon: const Icon(Icons.book),
                label: const Text('Catalogue'),
              ),
          ],
        ),
      ],
    );
  }


  Future<void> _saveOrder() async {
    // Accès permanent : suppression des vérifications d'abonnement

    if (_formKey.currentState!.validate()) {
      if (_selectedClient == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner un client.')),
        );
        return;
      }

      final now = DateTime.now();
      final totalAmount = double.parse(_totalAmountController.text);
      final advancePayment = double.tryParse(_advancePaymentController.text) ?? 0.0;
      final remainingAmount = totalAmount - advancePayment;

      final order = Order(
        id: widget.order?.id,
        clientId: _selectedClient!.id!,
        measurementId: _selectedMeasurement?.id,
        outfitType: _outfitTypeController.text,
        modelDescription: _modelDescriptionController.text.isEmpty ? null : _modelDescriptionController.text,
        modelPhotoPath: _modelPhoto?.path,
        fabricPhotoPath: _fabricPhoto?.path,
        orderDate: _orderDate,
        deliveryDate: _deliveryDate,
        status: _selectedStatus,
        totalAmount: totalAmount,
        advancePayment: advancePayment,
        remainingAmount: remainingAmount,
        createdAt: widget.order?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.order == null) {
        await _orderService.insertOrder(order);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commande ajoutée avec succès!')),
        );
      } else {
        await _orderService.updateOrder(order);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commande mise à jour avec succès!')),
        );
      }
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.order == null ? 'Ajouter une commande' : 'Modifier la commande'),
      ),
      body: _isLoadingClients
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<Client>(
                      value: _selectedClient,
                      hint: const Text('Sélectionner un client'),
                      onChanged: (Client? newValue) {
                        setState(() {
                          _selectedClient = newValue;
                          _selectedMeasurement = null; // Reset measurement when client changes
                          if (newValue != null) {
                            _loadMeasurementsForClient(newValue.id!);
                          } else {
                            _measurements = [];
                          }
                        });
                      },
                      items: _clients.map<DropdownMenuItem<Client>>((Client client) {
                        return DropdownMenuItem<Client>(
                          value: client,
                          child: Text('${client.name} (${client.phone})'),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null) {
                          return 'Veuillez sélectionner un client.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    if (_selectedClient != null) ...[
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<Measurement>(
                              value: _selectedMeasurement,
                              hint: const Text('Sélectionner une mesure'),
                              onChanged: (Measurement? newValue) {
                                setState(() {
                                  _selectedMeasurement = newValue;
                                });
                              },
                              items: _measurements.map<DropdownMenuItem<Measurement>>((Measurement measurement) {
                                return DropdownMenuItem<Measurement>(
                                  value: measurement,
                                  child: Text('Mesure du ${DateFormat('dd/MM/yyyy').format(measurement.takenAt)}'),
                                );
                              }).toList(),
                              validator: (value) {
                                if (value == null) {
                                  return 'Veuillez sélectionner une mesure.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _selectedClient == null
                                ? null
                                : () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MeasurementFormScreen(clientId: _selectedClient!.id!),
                                      ),
                                    );
                                    // Reload measurements and select the newest one
                                    await _loadMeasurementsForClient(_selectedClient!.id!, initialMeasurementId: _measurements.isEmpty ? null : _measurements.first.id);
                                  },
                            child: const Text('Ajouter'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                    ],
                    TextFormField(
                      controller: _outfitTypeController,
                      decoration: const InputDecoration(
                        labelText: 'Type de tenue',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer le type de tenue.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _modelDescriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Modèle (description)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16.0),
                    _buildPhotoPicker(
                      title: 'Photo du modèle (design)',
                      imageFile: _modelPhoto,
                      onPickFromCamera: () => _pickImage(ImageSource.camera, (file) => _modelPhoto = file),
                      onPickFromGallery: () => _pickImage(ImageSource.gallery, (file) => _modelPhoto = file),
                      onPickFromCatalog: () async {
                        final selectedModel = await Navigator.push<ClothingModel>(
                          context,
                          MaterialPageRoute(builder: (context) => const CatalogListScreen(isSelectionMode: true)),
                        );
                        if (selectedModel != null) {
                          setState(() {
                            _modelPhoto = File(selectedModel.photoPath);
                            _modelDescriptionController.text = selectedModel.name;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16.0),
                    _buildPhotoPicker(
                      title: 'Photo du tissu',
                      imageFile: _fabricPhoto,
                      onPickFromCamera: () => _pickImage(ImageSource.camera, (file) => _fabricPhoto = file),
                      onPickFromGallery: () => _pickImage(ImageSource.gallery, (file) => _fabricPhoto = file),
                    ),
                    const SizedBox(height: 16.0),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Date de commande: ${DateFormat('dd/MM/yyyy').format(_orderDate)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _selectDate(context, isOrderDate: true),
                          child: const Text('Choisir'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Date de livraison: ${DateFormat('dd/MM/yyyy').format(_deliveryDate)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _selectDate(context, isOrderDate: false),
                          child: const Text('Choisir'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    DropdownButtonFormField<OrderStatus>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Statut de la commande',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (OrderStatus? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedStatus = newValue;
                          });
                        }
                      },
                      items: OrderStatus.values.map<DropdownMenuItem<OrderStatus>>((OrderStatus status) {
                        return DropdownMenuItem<OrderStatus>(
                          value: status,
                          child: Text(status.toLocalizedString()),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _totalAmountController,
                      decoration: const InputDecoration(
                        labelText: 'Montant total (FCFA)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty || double.tryParse(value) == null) {
                          return 'Veuillez entrer un montant total valide.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _advancePaymentController,
                      decoration: const InputDecoration(
                        labelText: 'Avance payée (FCFA) (optionnel)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty && double.tryParse(value) == null) {
                          return 'Veuillez entrer un montant valide.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32.0),
                    ElevatedButton(
                      onPressed: _saveOrder,
                      child: Text(widget.order == null ? 'Ajouter la commande' : 'Mettre à jour la commande'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

