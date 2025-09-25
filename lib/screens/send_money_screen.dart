import 'package:flutter/material.dart';
import '../utils/fraud_detector.dart';
import '../utils/transaction_manager.dart';
import '../utils/pin_manager.dart';
import '../utils/language_manager.dart';

class SendMoneyScreen extends StatefulWidget {
  final void Function(Locale) onLocaleChanged;

  const SendMoneyScreen({Key? key, required this.onLocaleChanged}) : super(key: key);

  @override
  _SendMoneyScreenState createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final txManager = TransactionManager();

  @override
  void initState() {
    super.initState();
    txManager.init(); // ✅ Ensure DB is ready
  }

  Future<void> _handleSend() async {
    final recipient = _recipientController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (recipient.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter valid recipient and amount'), backgroundColor: Colors.red),
      );
      return;
    }

    final isFraud = FraudDetector.isSuspicious(recipient, amount);

    if (isFraud) {
      _showSecurityPrompt(recipient, amount);
    } else {
      await txManager.logTransaction(recipient, amount);
      Navigator.pop(context);
    }
  }

  void _showSecurityPrompt(String recipient, double amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('Security Check', style: TextStyle(color: Color(0xFF4b5320))),
        content: Text(
          'This transaction needs extra verification. Please re-enter your PIN to continue.',
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Color(0xFFf5f5e9),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _promptPinVerification(recipient, amount);
            },
            child: Text('Verify', style: TextStyle(color: Color(0xFF708238))),
          ),
        ],
      ),
    );
  }

  void _promptPinVerification(String recipient, double amount) {
    final pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Enter PIN'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final isValid = await PinManager().verifyPin(pinController.text);
              Navigator.pop(context);
              if (isValid) {
                await txManager.logTransaction(recipient, amount);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.red),
                );
              }
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('RuralSecure — ${LanguageManager.get(context, 'sendMoney')}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _recipientController,
                decoration: InputDecoration(labelText: 'Recipient'),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Amount'),
              ),
              SizedBox(height: 24),
              GestureDetector(
                onTap: _handleSend,
                child: Text(
                  'Send',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFF4b5320),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
