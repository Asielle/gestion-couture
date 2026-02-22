import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:gestion_couture/models/order.dart';
import 'package:gestion_couture/models/client.dart';
import 'package:gestion_couture/models/measurement.dart';
import 'package:gestion_couture/services/local_storage_service.dart';
// cleaned unused imports (no subscription checks required)

class PdfService {
  final LocalStorageService _storageService = LocalStorageService();

  Future<void> generateAndShareOrderReceipt(BuildContext context, Order order, Client client, Measurement? measurement) async {
    // Plus de vérification d'abonnement : accès permanent à toutes les fonctionnalités

    final pdf = pw.Document();
    final config = await _storageService.loadConfig();
    final fashionHouseName = config['fashionHouseName'] ?? 'Gestion Couture';
    final managerName = config['managerName'] ?? '';
    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final orderDateStr = DateFormat('dd/MM/yyyy').format(order.orderDate);
    final deliveryDateStr = DateFormat('dd/MM/yyyy').format(order.deliveryDate);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(fashionHouseName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Gérant: $managerName'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('REÇU DE COMMANDE', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Date: $dateStr'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Client Info
                pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('CLIENT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('Nom: ${client.name}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Order Details
              pw.Text('DÉTAILS DE LA COMMANDE', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.SizedBox(height: 5),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Tenue:'),
                pw.Text(order.outfitType),
              ]),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Description:'),
                pw.Text(order.modelDescription ?? 'N/A'),
              ]),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Date de commande:'),
                pw.Text(orderDateStr),
              ]),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Date de livraison prévue:'),
                pw.Text(deliveryDateStr),
              ]),
              pw.SizedBox(height: 10),

              // Financial Details
              pw.Divider(),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('TOTAL:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('${order.totalAmount} FCFA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ]),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('Avance payée:'),
                pw.Text('${order.advancePayment} FCFA'),
              ]),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text('RESTE À PAYER:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
                pw.Text('${order.remainingAmount} FCFA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
              ]),
              pw.SizedBox(height: 20),

              // Measurements if available
              if (measurement != null) ...[
                pw.Text('MESURES DU CLIENT', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.Divider(),
                pw.SizedBox(height: 5),
                pw.Wrap(
                  spacing: 20,
                  runSpacing: 10,
                  children: [
                    if (measurement.shoulders != null) _buildMeasureItem('Épaules', measurement.shoulders!),
                    if (measurement.chest != null) _buildMeasureItem('Poitrine', measurement.chest!),
                    if (measurement.sleeves != null) _buildMeasureItem('Manches', measurement.sleeves!),
                    if (measurement.length != null) _buildMeasureItem('Longueur', measurement.length!),
                    if (measurement.waist != null) _buildMeasureItem('Taille', measurement.waist!),
                    if (measurement.hips != null) _buildMeasureItem('Hanches', measurement.hips!),
                    if (measurement.thigh != null) _buildMeasureItem('Cuisse', measurement.thigh!),
                    if (measurement.pantLength != null) _buildMeasureItem('Long. Pantalon', measurement.pantLength!),
                    if (measurement.armCircumference != null) _buildMeasureItem('Tour de bras', measurement.armCircumference!),
                  ],
                ),
              ],

              pw.Spacer(),
              pw.Center(
                child: pw.Text('Merci pour votre confiance !', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
              ),
            ],
          );
        },
      ),
    );

    // Save and Share
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/recu_commande_${order.id}.pdf");
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(file.path)], text: 'Voici votre reçu de commande pour ${order.outfitType}');
  }

  pw.Widget _buildMeasureItem(String label, double value) {
    return pw.Container(
      width: 120,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('$label:'),
          pw.Text('$value cm', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
