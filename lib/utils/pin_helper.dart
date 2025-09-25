import 'dart:convert';
import 'package:crypto/crypto.dart';

class PinHelper {
  static String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  static bool verifyPin(String input, String storedHash) {
    return hashPin(input) == storedHash;
  }
}
