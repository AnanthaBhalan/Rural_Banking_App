import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class FraudDashboard extends StatefulWidget {
  @override
  State<FraudDashboard> createState() => _FraudDashboardState();
}

class _FraudDashboardState extends State<FraudDashboard> {
  List<Map<String, dynamic>> _flagged = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.getFraudTransactions();
    setState(() => _flagged = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fraud Dashboard')),
      body: _flagged.isEmpty
          ? Center(child: Text('No fraud detected'))
          : ListView.builder(
              itemCount: _flagged.length,
              itemBuilder: (context, index) {
                final tx = _flagged[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('₹${tx['amount']}'),
                    subtitle: Text(tx['date']),
                    trailing: Text('⚠️ ${tx['status']}'),
                  ),
                );
              },
            ),
    );
  }
}
