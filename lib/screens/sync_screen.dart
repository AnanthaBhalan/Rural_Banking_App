import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../db/database_helper.dart';
import '../utils/encryption_helper.dart';

class SyncScreen extends StatefulWidget {
  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _isOnline = false;
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _loadTransactions();
  }

  Future<void> _checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    setState(() {
      _isOnline = result != ConnectivityResult.none;
    });
  }

  Future<void> _loadTransactions() async {
    final data = await DatabaseHelper.getAllTransactions();
    setState(() {
      _transactions = data;
    });
  }

  void _syncNow() {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No internet. Cannot sync now.')),
      );
      return;
    }

    for (var tx in _transactions) {
      final encryptedAmount = EncryptionHelper.encrypt(tx['amount']);
      print('Encrypted ₹${tx['amount']} → $encryptedAmount');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Synced ${_transactions.length} transactions')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sync Transactions')),
      body: Column(
        children: [
          ListTile(
            title: Text('Connectivity'),
            subtitle: Text(_isOnline ? 'Online ✅' : 'Offline ❌'),
            trailing: IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _checkConnectivity,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _syncNow,
                  child: Text('Sync Now'),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/fraud'),
                  child: Text('View Fraud Dashboard'),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/transactions'),
                  child: Text('View Offline Transactions'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final tx = _transactions[index];
                final encryptedAmount = EncryptionHelper.encrypt(tx['amount']);
                final decryptedAmount = EncryptionHelper.decrypt(encryptedAmount);

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text('₹$decryptedAmount'),
                    subtitle: Text(tx['date']),
                    trailing: Text(tx['status']),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
