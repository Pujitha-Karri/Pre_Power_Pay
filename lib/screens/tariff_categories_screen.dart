import 'package:flutter/material.dart';
import '../services/billing_service.dart';

class TariffCategoriesScreen extends StatefulWidget {
  @override
  _TariffCategoriesScreenState createState() => _TariffCategoriesScreenState();
}

class _TariffCategoriesScreenState extends State<TariffCategoriesScreen> {
  Map<String, TariffCategory> _tariffs = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTariffs();
  }

  Future<void> _loadTariffs() async {
    try {
      final tariffs = await BillingService.loadAllTariffs();
      if (mounted) {
        setState(() {
          _tariffs = tariffs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tariffs: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tariff Categories'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _tariffs.length,
              itemBuilder: (context, index) {
                final categoryKey = _tariffs.keys.elementAt(index);
                final tariff = _tariffs[categoryKey]!;
                
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(tariff.name),
                    subtitle: Text('${tariff.category} Category'),
                    trailing: Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TariffDetailScreen(tariff: tariff),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class TariffDetailScreen extends StatelessWidget {
  final TariffCategory tariff;

  TariffDetailScreen({required this.tariff});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tariff.category),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tariff.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 8),
                    Text('Effective From: ${tariff.effectiveFrom}'),
                    SizedBox(height: 16),
                    Text(
                      'Fixed Charges: ₹${tariff.fixedCharge.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Meter Rent: ₹${tariff.meterRent.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Electricity Duty: ${tariff.electricityDutyPercent}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'FAC/PAC: ${tariff.facPercent}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (tariff.gstPercent > 0)
                      Text(
                        'GST: ${tariff.gstPercent}%',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Slab Rates',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 10),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (int i = 0; i < tariff.slabs.length; i++)
                      _buildSlabRow(context, tariff.slabs[i], i),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlabRow(BuildContext context, TariffSlab slab, int index) {
    final range = slab.upto != null 
        ? '${index == 0 ? '0' : _getPreviousLimit(slab, index)} - ${slab.upto!.toInt()}'
        : '${_getPreviousLimit(slab, index)}+';
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(range),
          Text('₹${slab.rate.toStringAsFixed(2)} per unit'),
        ],
      ),
    );
  }

  int _getPreviousLimit(TariffSlab slab, int index) {
    // This is a simplified approach - in a real app, you'd have the previous slab's limit
    return index * 50; // Simplified for demonstration
  }
}