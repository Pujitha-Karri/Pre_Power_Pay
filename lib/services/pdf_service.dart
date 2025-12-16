import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class PdfService {
  // Generate electricity bill PDF
  Future<File?> generateElectricityBill({
    required Map<String, dynamic> billData,
    required Map<String, dynamic> userData,
    required Map<String, dynamic> householdData,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                // Header
                pw.Text(
                  'ELECTRICITY BILL',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Company info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BESCOM - Bangalore Electricity Supply Company'),
                        pw.Text('Bangalore, Karnataka'),
                        pw.Text('Phone: 1912'),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Bill No: ${billData['billId'] ?? 'N/A'}'),
                        pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                
                // Customer info
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Customer Details',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text('Name: ${userData['name']}'),
                      pw.Text('Address: ${householdData['flatNumber']}, Building ${householdData['buildingId']}'),
                      pw.Text('Meter No: ${householdData['meterNumber']}'),
                      pw.Text('CA No: ${householdData['caNumber']}'),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Bill details
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Particulars'),
                          pw.Text('Amount (₹)'),
                        ],
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Energy Charges'),
                          pw.Text(billData['energyCharge'].toStringAsFixed(2)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Fixed Charges'),
                          pw.Text(billData['fixedCharge'].toStringAsFixed(2)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Electricity Duty'),
                          pw.Text(billData['electricityDuty'].toStringAsFixed(2)),
                        ],
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'Total Amount',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                          pw.Text(
                            billData['totalBill'].toStringAsFixed(2),
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Units consumed
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Units Consumed'),
                          pw.Text('${billData['unitsConsumed'].toStringAsFixed(2)} kWh'),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Billing Period'),
                          pw.Text(billData['month'] ?? 'N/A'),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Footer
                pw.Text(
                  'Thank you for using BESCOM services',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text('This is a computer generated bill'),
              ],
            );
          },
        ),
      );

      // Save PDF to file
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/electricity_bill_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      print('Error generating PDF: $e');
      return null;
    }
  }

  // Generate payment receipt PDF
  Future<File?> generatePaymentReceipt({
    required Map<String, dynamic> transactionData,
    required Map<String, dynamic> userData,
    required Map<String, dynamic> householdData,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                // Header
                pw.Text(
                  'PAYMENT RECEIPT',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Company info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BESCOM - Bangalore Electricity Supply Company'),
                        pw.Text('Bangalore, Karnataka'),
                        pw.Text('Phone: 1912'),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Receipt No: ${transactionData['transactionId']}'),
                        pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                
                // Customer info
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Customer Details',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text('Name: ${userData['name']}'),
                      pw.Text('Address: ${householdData['flatNumber']}, Building ${householdData['buildingId']}'),
                      pw.Text('Meter No: ${householdData['meterNumber']}'),
                      pw.Text('CA No: ${householdData['caNumber']}'),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Payment details
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Description'),
                          pw.Text('Amount (₹)'),
                        ],
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Recharge Amount'),
                          pw.Text(transactionData['amount'].toStringAsFixed(2)),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Units Purchased'),
                          pw.Text('${transactionData['units'].toStringAsFixed(2)} kWh'),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Payment Method'),
                          pw.Text(transactionData['paymentMethod']),
                        ],
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'Total Amount Paid',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                          pw.Text(
                            transactionData['amount'].toStringAsFixed(2),
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Balance info
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  padding: pw.EdgeInsets.all(10),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Balance After Recharge'),
                          pw.Text('₹${transactionData['balanceAfter'].toStringAsFixed(2)}'),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Units After Recharge'),
                          pw.Text('${transactionData['balanceAfterUnits']?.toStringAsFixed(2) ?? 'N/A'} kWh'),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Footer
                pw.Text(
                  'Thank you for your payment',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text('This is a computer generated receipt'),
              ],
            );
          },
        ),
      );

      // Save PDF to file
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/payment_receipt_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      print('Error generating PDF: $e');
      return null;
    }
  }
}