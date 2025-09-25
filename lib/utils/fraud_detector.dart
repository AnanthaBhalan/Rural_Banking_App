class FraudDetector {
  static bool isSuspicious(String recipient, double amount) {
    // Simple rule: flag if amount > ₹10,000 or recipient is blacklisted
    final blacklist = ['suspicious_vendor', 'unknown_account'];
    return amount > 10000 || blacklist.contains(recipient.toLowerCase());
  }
}
