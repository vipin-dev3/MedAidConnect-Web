import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class PaymentPersistenceService {
  static const String _key = 'pending_verifications';

  Future<void> savePendingVerification(Map<String, dynamic> verificationData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list = prefs.getStringList(_key) ?? [];
      list.add(jsonEncode(verificationData));
      await prefs.setStringList(_key, list);
      debugPrint("Saved pending verification for retry: ${verificationData['paymentId']}");
    } catch (e) {
      debugPrint("Error saving verification: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getPendingVerifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list = prefs.getStringList(_key) ?? [];
      return list.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> removeVerification(String paymentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list = prefs.getStringList(_key) ?? [];
      list.removeWhere((item) {
        final data = jsonDecode(item);
        return data['paymentId'] == paymentId;
      });
      await prefs.setStringList(_key, list);
    } catch (e) {
      debugPrint("Error removing verification: $e");
    }
  }
}
