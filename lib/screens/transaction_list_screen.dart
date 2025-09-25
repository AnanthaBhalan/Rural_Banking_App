import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../utils/transaction_manager.dart';
import '../utils/language_manager.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({Key? key}) : super(key: key);

  @override
  _TransactionListScreenState createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final txManager = TransactionManager();
  List<Map<String, dynamic>> transactions = [];
  bool isOnline = true;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    await txManager.init();
    final txs = await txManager.getAll();
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      transactions = txs;
      isOnline = connectivityResult != ConnectivityResult.none;
    });
  }

  Future<void> syncUnsyncedTransactions() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('No Internet', style: TextStyle(color: Color(0xFF4b5320))),
          content: Text(
            'You are offline. Sync will retry when connected.',
            style: TextStyle(color: Colors.black87),
          ),
          backgroundColor: Color(0xFFf5f5e9),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK', style: TextStyle(color: Color(0xFF708238))),
            ),
          ],
        ),
      );
      return;
    }

    final unsynced = transactions.where((tx) => tx['synced'] == 0).toList();

    for (var tx in unsynced) {
      await txManager.markSynced(tx['id']);
    }

    await loadTransactions();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Synced ${unsynced.length} transactions'),
        backgroundColor: Color(0xFF708238),
      ),
    );
  }

  Widget buildSyncBanner(bool isOnline) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      color: isOnline ? Colors.green[100] : Colors.red[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isOnline ? Icons.cloud_done : Icons.cloud_off,
            color: isOnline ? Colors.green : Colors.red,
          ),
          SizedBox(width: 8),
          Text(
            isOnline ? 'Online: Sync available' : 'Offline: Sync disabled',
            style: TextStyle(color: Color(0xFF4b5320), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('RuralSecure — ${LanguageManager.get(context, 'viewTransactions')}'),
      ),
      body: Column(
        children: [
          buildSyncBanner(isOnline),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: syncUnsyncedTransactions,
            child: Text('Sync Unsynced'),
          ),
          Expanded(
            child: transactions.isEmpty
                ? Center(child: Text('No transactions found'))
                : ListView.builder(
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        color: Color(0xFFe0e0d1),
                        child: ListTile(
                          title: Text(
                            '₹${tx['amount']} to ${tx['recipient']}',
                            style: TextStyle(color: Color(0xFF4b5320)),
                          ),
                          subtitle: Text(tx['timestamp']),
                          trailing: tx['synced'] == 1
                              ? Icon(Icons.cloud_done, color: Colors.green)
                              : Icon(Icons.cloud_off, color: Colors.red),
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
