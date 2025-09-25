import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class TransactionScreen extends StatefulWidget {
  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.getAllTransactions();
    setState(() => _transactions = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Offline Transactions')),
      body: _transactions.isEmpty
          ? Center(child: Text('No transactions'))
          : ListView.builder(
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final tx = _transactions[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('₹${tx['amount']}'),
                    subtitle: Text(tx['date']),
                    trailing: Text(tx['status']),
                  ),
                );
              },
            ),
    );
  }
}
