import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/payment.dart';

/// Historial de pagos reales. Se guarda en el teléfono y sobrevive al cerrar la app.
class PaymentStore extends ChangeNotifier {
  PaymentStore._();
  static final PaymentStore instance = PaymentStore._();

  static const _kPayments = 'payments_json';

  late SharedPreferences _prefs;
  List<PaymentItem> _payments = [];

  List<PaymentItem> get payments => List.unmodifiable(_payments);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _readFromPrefs();
  }

  Future<void> reload() async {
    await _prefs.reload();
    _readFromPrefs();
    notifyListeners();
  }

  void _readFromPrefs() {
    final raw = _prefs.getString(_kPayments);
    if (raw == null || raw.isEmpty) {
      _payments = [];
      return;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Stored payment history is not a list.');
      }

      final restored = <PaymentItem>[];
      for (var index = 0; index < decoded.length; index++) {
        final item = decoded[index];
        if (item is! Map) continue;
        try {
          restored.add(PaymentItem.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {
          // Keep other valid payments if one stored record is damaged.
          debugPrint('Skipped malformed stored payment at index $index.');
        }
      }
      _payments = restored..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      debugPrint('No se pudo leer el historial de pagos: $e');
      _payments = [];
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(_kPayments, jsonEncode(_payments.map((p) => p.toJson()).toList()));
    notifyListeners();
  }

  Future<PaymentItem> add({
    required String payerName,
    required PaymentMethod method,
    required double amount,
    DateTime? createdAt,
    bool announced = true,
  }) async {
    final payment = PaymentItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      payerName: payerName.trim(),
      method: method,
      amount: amount,
      createdAt: createdAt ?? DateTime.now(),
      announced: announced,
    );
    _payments.insert(0, payment);
    await _persist();
    return payment;
  }

  /// Inserta un pago capturado de una notificación. Devuelve false si ya existía.
  Future<bool> ingest(PaymentItem payment) async {
    if (_payments.any((p) => p.id == payment.id)) return false;
    final duplicate = _payments.any(
      (p) =>
          p.payerName.toLowerCase() == payment.payerName.toLowerCase() &&
          (p.amount - payment.amount).abs() < 0.009 &&
          p.createdAt.difference(payment.createdAt).abs() < const Duration(seconds: 12),
    );
    if (duplicate) return false;
    _payments.insert(0, payment);
    await _persist();
    return true;
  }

  Future<void> remove(String id) async {
    _payments.removeWhere((p) => p.id == id);
    await _persist();
  }

  List<PaymentItem> forDay(DateTime day) =>
      _payments.where((p) => DateLabels.sameDay(p.createdAt, day)).toList();

  List<PaymentItem> forMonth(DateTime month) =>
      _payments.where((p) => DateLabels.sameMonth(p.createdAt, month)).toList();

  List<PaymentItem> forYear(int year) => _payments.where((p) => DateLabels.sameYear(p.createdAt, year)).toList();

  double totalOf(Iterable<PaymentItem> items) => items.fold(0, (sum, p) => sum + p.amount);

  double get totalToday => totalOf(forDay(DateTime.now()));

  PaymentItem? get latest => _payments.isEmpty ? null : _payments.first;
}
