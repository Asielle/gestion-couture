import 'package:flutter/material.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/services/measurement_service.dart';
import 'package:intl/intl.dart';
import 'package:gestion_couture/utils/extensions.dart'; // Import the new extensions file
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class MeasurementFormScreen extends StatefulWidget {
  final int clientId;
  final Measurement? measurement; // Optional measurement for editing

  const MeasurementFormScreen({super.key, required this.clientId, this.measurement});

  @override
  State<MeasurementFormScreen> createState() => _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends State<MeasurementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MeasurementService _measurementService = MeasurementService();
  final PageController _pageController = PageController();
  int _currentPage = 0;

  Measurement? _previousMeasurement; // To store the previous measurement for comparison

  // Controllers for form fields
  final TextEditingController _shouldersController = TextEditingController();
  final TextEditingController _chestController = TextEditingController();
  final TextEditingController _sleevesController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _waistController = TextEditingController();
  final TextEditingController _hipsController = TextEditingController();
  final TextEditingController _thighController = TextEditingController();
  final TextEditingController _pantLengthController = TextEditingController();
  final TextEditingController _armCircumferenceController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  final TextEditingController _stylistNoteController = TextEditingController();

  DateTime _selectedTakenAt = DateTime.now();
  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
    _loadPreviousMeasurement(); // Load previous measurement for comparison
    if (widget.measurement != null) {
      // Initialize form with existing measurement data for editing
      _shouldersController.text = widget.measurement!.shoulders?.toString() ?? '';
      _chestController.text = widget.measurement!.chest?.toString() ?? '';
      _sleevesController.text = widget.measurement!.sleeves?.toString() ?? '';
      _lengthController.text = widget.measurement!.length?.toString() ?? '';
      _waistController.text = widget.measurement!.waist?.toString() ?? '';
      _hipsController.text = widget.measurement!.hips?.toString() ?? '';
      _thighController.text = widget.measurement!.thigh?.toString() ?? '';
      _pantLengthController.text = widget.measurement!.pantLength?.toString() ?? '';
      _armCircumferenceController.text = widget.measurement!.armCircumference?.toString() ?? '';
      _costController.text = widget.measurement!.cost.toString();
      _selectedTakenAt = widget.measurement!.takenAt;
      _stylistNoteController.text = widget.measurement!.stylistNote ?? '';
      if (widget.measurement!.photoPath != null) {
        _pickedImage = File(widget.measurement!.photoPath!);
      }
    } else {
      // Set default cost for new measurement
      _costController.text = '0.0';
    }
  }

  Future<void> _loadPreviousMeasurement() async {
    // Get all measurements for the client, sorted by date (newest first)
    final allMeasurements = await _measurementService.getMeasurementsForClient(widget.clientId);
    if (allMeasurements.isNotEmpty) {
      // If we are editing, exclude the current measurement from being the "previous" one
      if (widget.measurement != null) {
        _previousMeasurement = allMeasurements.firstWhereOrNull(
          (m) => m.id != widget.measurement!.id,
          // If the current measurement is the only one, or no other measurement is found, _previousMeasurement will remain null
        );
      } else {
        // If adding a new measurement, the most recent one is the previous one
        _previousMeasurement = allMeasurements.first;
      }
    }
    setState(() {}); // Rebuild to display previous measurements
  }

  @override
  void dispose() {
    _shouldersController.dispose();
    _chestController.dispose();
    _sleevesController.dispose();
    _lengthController.dispose();
    _waistController.dispose();
    _hipsController.dispose();
    _thighController.dispose();
    _pantLengthController.dispose();
    _armCircumferenceController.dispose();
    _costController.dispose();
    _stylistNoteController.dispose();
    _pageController.dispose();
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedTakenAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedTakenAt) {
      setState(() {
        _selectedTakenAt = picked;
      });
    }
  }

  Future<void> _saveMeasurement() async {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final measurement = Measurement(
        id: widget.measurement?.id,
        clientId: widget.clientId,
        shoulders: double.tryParse(_shouldersController.text),
        chest: double.tryParse(_chestController.text),
        sleeves: double.tryParse(_sleevesController.text),
        length: double.tryParse(_lengthController.text),
        waist: double.tryParse(_waistController.text),
        hips: double.tryParse(_hipsController.text),
        thigh: double.tryParse(_thighController.text),
        pantLength: double.tryParse(_pantLengthController.text),
        armCircumference: double.tryParse(_armCircumferenceController.text),
        cost: double.parse(_costController.text),
        takenAt: _selectedTakenAt,
        stylistNote: _stylistNoteController.text.isEmpty ? null : _stylistNoteController.text,
        photoPath: _pickedImage?.path,
        createdAt: widget.measurement?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.measurement == null) {
        await _measurementService.insertMeasurement(measurement);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mesure ajoutée avec succès!')),
        );
      } else {
        await _measurementService.updateMeasurement(measurement);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mesure mise à jour avec succès!')),
        );
      }
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Widget _buildMeasurementInputField({
    required TextEditingController controller,
    required String labelText,
    double? previousValue,
  }) {
    Color? textColor;
    String? comparisonText;
    if (previousValue != null) {
      final currentValue = double.tryParse(controller.text);
      if (currentValue != null) {
        final difference = currentValue - previousValue;
        if (difference.abs() > 2) { // Highlight if difference is more than 2cm
          textColor = difference > 0 ? Colors.green : Colors.red;
        }
      }
      comparisonText = 'Précédent: ${previousValue.toStringAsFixed(1)} cm';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: '$labelText (cm)',
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value != null && value.isNotEmpty) {
              if (double.tryParse(value) == null) {
                return 'Veuillez entrer un nombre valide.';
              }
            }
            return null; // Optional field
          },
        ),
        if (comparisonText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4.0, left: 8.0),
            child: Text(
              comparisonText,
              style: TextStyle(color: textColor ?? Theme.of(context).textTheme.bodySmall?.color),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildPages() {
    return [
      // Page 1: Haut du corps
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Haut du Corps', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildMeasurementInputField(
              controller: _shouldersController,
              labelText: 'Épaules',
              previousValue: _previousMeasurement?.shoulders,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _chestController,
              labelText: 'Poitrine',
              previousValue: _previousMeasurement?.chest,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _sleevesController,
              labelText: 'Manches',
              previousValue: _previousMeasurement?.sleeves,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _armCircumferenceController,
              labelText: 'Tour du bras',
              previousValue: _previousMeasurement?.armCircumference,
            ),
          ],
        ),
      ),
      // Page 2: Bas du corps
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Bas du Corps', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildMeasurementInputField(
              controller: _waistController,
              labelText: 'Ceinture',
              previousValue: _previousMeasurement?.waist,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _hipsController,
              labelText: 'Fesses',
              previousValue: _previousMeasurement?.hips,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _thighController,
              labelText: 'Cuisse',
              previousValue: _previousMeasurement?.thigh,
            ),
            const SizedBox(height: 16.0),
            _buildMeasurementInputField(
              controller: _pantLengthController,
              labelText: 'Longueur du pantalon',
              previousValue: _previousMeasurement?.pantLength,
            ),
          ],
        ),
      ),
      // Page 3: Informations Générales
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Informations Générales', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildMeasurementInputField(
              controller: _lengthController,
              labelText: 'Longueur totale', // Renamed for clarity on this page
              previousValue: _previousMeasurement?.length,
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: 'Coût (FCFA)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty || double.tryParse(value) == null) {
                  return 'Veuillez entrer un coût valide.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Date de prise: ${DateFormat('dd/MM/yyyy').format(_selectedTakenAt)}',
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
              controller: _stylistNoteController,
              decoration: const InputDecoration(
                labelText: 'Note du styliste (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      // Page 4: Photo de la mesure
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Photo de la mesure', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (_pickedImage != null)
              Expanded(
                child: Image.file(_pickedImage!, fit: BoxFit.cover),
              )
            else
              Expanded(
                child: Center(
                  child: Text(
                    'Aucune image sélectionnée.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Prendre une photo'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choisir depuis la galerie'),
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.measurement == null ? 'Ajouter une mesure' : 'Modifier la mesure'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                children: _buildPages(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    ElevatedButton(
                      onPressed: () {
                        _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                      },
                      child: const Text('Précédent'),
                    ),
                  const Spacer(),
                  if (_currentPage < _buildPages().length - 1)
                    ElevatedButton(
                      onPressed: () {
                        // Validate current page before moving to next
                        // For simplicity, not adding per-page validation here,
                        // but _formKey.currentState!.validate() will check all at once on save.
                        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                      },
                      child: const Text('Suivant'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _saveMeasurement,
                      child: Text(widget.measurement == null ? 'Ajouter' : 'Mettre à jour'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

