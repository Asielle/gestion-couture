import 'package:flutter/material.dart';
import 'package:gestion_couture/models/client.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/services/client_service.dart';
import 'package:gestion_couture/services/measurement_service.dart';
import 'package:gestion_couture/screens/measurement_form_screen.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class MeasurementListScreen extends StatefulWidget {
  final int clientId; // Measurements are always linked to a client

  const MeasurementListScreen({super.key, required this.clientId});

  @override
  State<MeasurementListScreen> createState() => _MeasurementListScreenState();
}

class _MeasurementListScreenState extends State<MeasurementListScreen> {
  final MeasurementService _measurementService = MeasurementService();
  final ClientService _clientService = ClientService(); // To get client name
  late Future<List<Measurement>> _measurementsFuture;
  late Future<Client?> _clientFuture;

  @override
  void initState() {
    super.initState();
    _loadMeasurements();
    _clientFuture = _clientService.getClientById(widget.clientId);
  }

  void _loadMeasurements() {
    setState(() {
      _measurementsFuture = _measurementService.getMeasurementsForClient(widget.clientId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<Client?>(
          future: _clientFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
              return Text('Mesures de ${snapshot.data!.name}');
            }
            return const Text('Mesures');
          },
        ),
      ),
      body: FutureBuilder<List<Measurement>>(
        future: _measurementsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucune mesure pour ce client.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final measurement = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    leading: measurement.photoPath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4.0),
                            child: Image.file(
                              File(measurement.photoPath!),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.straighten, size: 40),
                    title: Text('Mesure du ${DateFormat('dd/MM/yyyy').format(measurement.takenAt)}'),
                    subtitle: Text('Coût: ${measurement.cost} FCFA'),
                    onTap: () async {
                      // TODO: Navigate to MeasurementDetailScreen (for comparison/full view)
                      // For now, tapping will allow editing
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MeasurementFormScreen(
                            clientId: widget.clientId,
                            measurement: measurement,
                          ),
                        ),
                      );
                      _loadMeasurements(); // Reload list after return
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MeasurementFormScreen(
                              clientId: widget.clientId,
                              measurement: measurement,
                            ),
                          ),
                        );
                        _loadMeasurements(); // Reload list after return
                      },
                    ),
                  ),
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
            MaterialPageRoute(
              builder: (context) => MeasurementFormScreen(clientId: widget.clientId),
            ),
          );
          _loadMeasurements(); // Reload list after return
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

