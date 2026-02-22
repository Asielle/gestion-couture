import 'package:flutter/material.dart';
import 'package:gestion_couture/models/appointment.dart';
import 'package:gestion_couture/models/client.dart'; // Assuming Client model exists
import 'package:gestion_couture/services/appointment_service.dart';
import 'package:gestion_couture/services/client_service.dart'; // Assuming ClientService exists
import 'package:intl/intl.dart';
// ignore_for_file: use_build_context_synchronously
import 'package:gestion_couture/utils/extensions.dart'; // Import the new extensions file

class AppointmentFormScreen extends StatefulWidget {
  final Appointment? appointment; // Optional appointment for editing
  final int? initialClientId; // Optional, if creating for a specific client

  const AppointmentFormScreen({super.key, this.appointment, this.initialClientId});

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AppointmentService _appointmentService = AppointmentService();
  final ClientService _clientService = ClientService(); // To fetch client names

  // Controllers for form fields
  final TextEditingController _noteController = TextEditingController();

  // Form values
  Client? _selectedClient;
  AppointmentType _selectedType = AppointmentType.measurement;
  DateTime _selectedDateTime = DateTime.now();

  List<Client> _clients = [];
  bool _isLoadingClients = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
    if (widget.appointment != null) {
      // Initialize form with existing appointment data for editing
      _noteController.text = widget.appointment!.note ?? '';
      _selectedType = widget.appointment!.type;
      _selectedDateTime = widget.appointment!.appointmentDateTime;
      _loadSelectedClient(widget.appointment!.clientId);
    } else if (widget.initialClientId != null) {
      _loadSelectedClient(widget.initialClientId!);
    }
  }

  Future<void> _loadClients() async {
    _clients = await _clientService.getClients();
    setState(() {
      _isLoadingClients = false;
      // If initialClientId is provided and not yet selected, try to find and set it
      if (widget.initialClientId != null && _selectedClient == null) {
        _selectedClient = _clients.firstWhereOrNull((client) => client.id == widget.initialClientId);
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
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate == null) return;
    if (!mounted) return;
    final localContext = context;
    final TimeOfDay? pickedTime = await showTimePicker(
      context: localContext,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime != null) {
      setState(() {
        _selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
      });
    }
  }

  Future<void> _saveAppointment() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (_formKey.currentState!.validate()) {
      if (_selectedClient == null) {
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner un client.')),
        );
        return;
      }

      final now = DateTime.now();
      final appointment = Appointment(
        id: widget.appointment?.id,
        clientId: _selectedClient!.id!,
        measurementId: null, // TODO: Implement measurement selection later if needed
        type: _selectedType,
        appointmentDateTime: _selectedDateTime,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        createdAt: widget.appointment?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.appointment == null) {
        await _appointmentService.insertAppointment(appointment);
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Rendez-vous ajouté avec succès!')),
        );
      } else {
        await _appointmentService.updateAppointment(appointment);
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Rendez-vous mis à jour avec succès!')),
        );
      }
      if (!mounted) return;
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.appointment == null ? 'Ajouter un rendez-vous' : 'Modifier le rendez-vous'),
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
                    // Client Selection Dropdown
                    DropdownButtonFormField<Client>(
                      value: _selectedClient,
                      hint: const Text('Sélectionner un client'),
                      onChanged: (Client? newValue) {
                        setState(() {
                          _selectedClient = newValue;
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

                    // Appointment Type Dropdown
                    DropdownButtonFormField<AppointmentType>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Type de rendez-vous',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (AppointmentType? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedType = newValue;
                          });
                        }
                      },
                      items: AppointmentType.values.map<DropdownMenuItem<AppointmentType>>((AppointmentType type) {
                        return DropdownMenuItem<AppointmentType>(
                          value: type,
                          child: Text(type.toLocalizedString()),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16.0),

                    // Date and Time Selection
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Date et Heure: ${DateFormat('dd/MM/yyyy HH:mm').format(_selectedDateTime)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _selectDateTime(context),
                          child: const Text('Choisir'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // Note field
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (optionnel)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 32.0),

                    // Save Button
                    ElevatedButton(
                      onPressed: _saveAppointment,
                      child: Text(widget.appointment == null ? 'Ajouter le rendez-vous' : 'Mettre à jour le rendez-vous'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

