import 'package:flutter/material.dart';
import '../widgets/language_toggle.dart';
import '../utils/language_manager.dart';

class SendMoneyScreen extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  SendMoneyScreen({required this.onLocaleChanged});

  @override
  _SendMoneyScreenState createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();

  Future<int> predictFraud(double amount) async {
    return amount > 10000 ? 1 : 0;
  }

  void saveTransaction() async {
    final recipient = _recipientController.text;
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final fraudFlag = await predictFraud(amount);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved: $recipient ₹$amount Fraud: $fraudFlag')),
    );

    _recipientController.clear();
    _amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final loc = LanguageManager.get;

    return Scaffold(
      appBar: AppBar(title: Text(loc(context, 'sendMoney'))),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            LanguageToggle(onLocaleChanged: widget.onLocaleChanged),
            TextField(
              controller: _recipientController,
              decoration: InputDecoration(labelText: 'Recipient'),
            ),
            TextField(
              controller: _amountController,
              decoration: InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveTransaction,
              child: Text(loc(context, 'sendMoney')),
            ),
          ],
        ),
      ),
    );
  }
}
