class FraudModelHelper {
  static bool isSuspicious(double amount, String recipient) {
    // Replace with actual model inference
    return amount > 10000 || recipient.toLowerCase().contains('suspicious');
  }
}
