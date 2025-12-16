import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import '../services/billing_service.dart';

class PdfGenerator {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  // Generate a professional electricity bill PDF
  static Future<Uint8List> generateMonthlyBillPdf({
    required BillResult bill,
    required Map<String, dynamic> user,
    required TariffCategory tariff,
    required double previousReading,
    required double currentReading,
  }) async {
    final doc = pw.Document();
    
    // Load logo
    final logoData = await rootBundle.load('assets/images/p3_logo.jpg');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    doc.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              // Header with logo and app name
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, width: 50, height: 50),
                  pw.Column(
                    children: [
                      pw.Text(
                        'P3 - Pre Power Pay',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Electricity Bill',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // User and billing information
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(user['name'] ?? 'N/A'),
                      pw.Text(user['caNumber'] ?? 'N/A'),
                      pw.Text(user['flatNumber'] ?? 'N/A'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Bill Date: ${_dateFormat.format(DateTime.now())}'),
                      pw.Text('Category: ${bill.category}'),
                      pw.Text('Bill No: ${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Meter readings
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  children: [
                    pw.Text('Meter Readings', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Previous Reading:'),
                        pw.Text(previousReading.toStringAsFixed(2)),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Current Reading:'),
                        pw.Text(currentReading.toStringAsFixed(2)),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Units Consumed:'),
                        pw.Text(bill.units.toStringAsFixed(2)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Slab-wise calculation table
              pw.Text('Energy Charges Breakdown', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Slab', 'Units', 'Rate (₹)', 'Amount (₹)'],
                  ...bill.slabBreakdown.map((s) => [
                    '${s.from}-${s.to}',
                    '${s.units.toStringAsFixed(2)}',
                    '${s.rate.toStringAsFixed(2)}',
                    '${s.amount.toStringAsFixed(2)}'
                  ]),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Charges summary
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Energy Charges:'),
                        pw.Text('₹${bill.energyCharges.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Fixed Charges:'),
                        pw.Text('₹${bill.fixedCharges.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Meter Rent:'),
                        pw.Text('₹${bill.meterRent.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Electricity Duty (${tariff.electricityDutyPercent}%):'),
                        pw.Text('₹${bill.electricityDuty.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('FAC/PAC (${tariff.facPercent}%):'),
                        pw.Text('₹${bill.fppac.toStringAsFixed(2)}'),
                      ],
                    ),
                    if (bill.gst > 0) ...[
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('GST (${tariff.gstPercent}%):'),
                          pw.Text('₹${bill.gst.toStringAsFixed(2)}'),
                        ],
                      ),
                    ],
                    pw.Divider(),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Total Payable:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('₹${bill.totalPayable.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Tariff information
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: pw_pdf.PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Tariff Information', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(tariff.name),
                    pw.Text('Effective From: ${tariff.effectiveFrom}'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return doc.save();
  }

  // Generate educational tariff explanation PDF
  static Future<Uint8List> generateTariffExplanationPdf() async {
    final doc = pw.Document();
    
    // Load logo
    final logoData = await rootBundle.load('assets/images/p3_logo.jpg');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    doc.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, width: 50, height: 50),
                  pw.Column(
                    children: [
                      pw.Text(
                        'P3 - Pre Power Pay',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Know Your Tariff',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // Title
              pw.Text('Understanding Your Electricity Bill', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 15),
              
              // Electricity Duty
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('What is Electricity Duty?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('Electricity Duty is a tax levied by the state government on the consumption of electricity. It is typically calculated as a percentage of the total energy charges, fixed charges, and meter rent. In Karnataka, the standard rate is 9% for most categories.'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // FAC/PAC
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('What is FAC/PAC?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('Fuel Adjustment Charge (FAC) or Power Adjustment Charge (PAC) is a mechanism to adjust the cost of fuel used in power generation. This charge is passed on to consumers to reflect the actual cost of fuel, which may vary from the estimated cost used in setting tariff rates.'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Slab System
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('How Slab System Works?', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('BESCOM uses a slab-based tariff system where different rates apply to different consumption brackets. For example, in the domestic category:'),
                    pw.SizedBox(height: 5),
                    pw.Text('• 0-50 units: ₹3.75 per unit'),
                    pw.Text('• 51-100 units: ₹5.20 per unit'),
                    pw.Text('• 101-200 units: ₹7.20 per unit'),
                    pw.Text('• Above 200 units: ₹8.50 per unit'),
                    pw.SizedBox(height: 5),
                    pw.Text('This means if you consume 120 units, you pay:'),
                    pw.Text('• First 50 units: 50 × ₹3.75 = ₹187.50'),
                    pw.Text('• Next 50 units: 50 × ₹5.20 = ₹260.00'),
                    pw.Text('• Remaining 20 units: 20 × ₹7.20 = ₹144.00'),
                    pw.Text('• Total energy charges: ₹591.50'),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Example Calculation
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Example Calculation', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('For a domestic consumer with 150 units consumption:'),
                    pw.SizedBox(height: 5),
                    pw.Text('Energy Charges:'),
                    pw.Text('• Slab 1 (0-50 units): 50 × ₹3.75 = ₹187.50'),
                    pw.Text('• Slab 2 (51-100 units): 50 × ₹5.20 = ₹260.00'),
                    pw.Text('• Slab 3 (101-150 units): 50 × ₹7.20 = ₹360.00'),
                    pw.Text('• Total Energy Charges = ₹807.50'),
                    pw.SizedBox(height: 5),
                    pw.Text('Other Charges:'),
                    pw.Text('• Fixed Charges: ₹100.00'),
                    pw.Text('• Meter Rent: ₹20.00'),
                    pw.Text('• Subtotal: ₹927.50'),
                    pw.Text('• Electricity Duty (9%): ₹83.48'),
                    pw.Text('• FAC (5% on energy): ₹40.38'),
                    pw.Text('• Total Payable: ₹1,051.36'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return doc.save();
  }
}