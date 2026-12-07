import 'package:flutter/material.dart';

enum PaymentMethod {
  yape('YP', 'Yape', Color(0xFFF3E8FF), Color(0xFF7E22CE)),
  plin('PL', 'Plin', Color(0xFFE0F2FE), Color(0xFF0284C7)),
  bcp('BCP', 'BCP Móvil', Color(0xFFDBEAFE), Color(0xFF1D4ED8)),
  interbank('IB', 'Interbank', Color(0xFFDCFCE7), Color(0xFF15803D)),
  bbva('BB', 'BBVA Perú', Color(0xFFE0E7FF), Color(0xFF1E40AF));

  final String code;
  final String label;
  final Color badgeBg;
  final Color badgeText;

  const PaymentMethod(this.code, this.label, this.badgeBg, this.badgeText);

  static PaymentMethod fromCode(String code) =>
      PaymentMethod.values.firstWhere((m) => m.code == code, orElse: () => PaymentMethod.yape);
}

class PaymentItem {
  final String id;
  final String payerName;
  final PaymentMethod method;
  final double amount;
  final DateTime createdAt;
  final bool announced;

  const PaymentItem({
    required this.id,
    required this.payerName,
    required this.method,
    required this.amount,
    required this.createdAt,
    this.announced = true,
  });

  String get timeLabel {
    final local = createdAt.toLocal();
    final hour24 = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  String get amountLabel => amount.toStringAsFixed(2);

  Map<String, dynamic> toJson() => {
        'id': id,
        'payerName': payerName,
        'method': method.code,
        'amount': amount,
        'createdAt': createdAt.toIso8601String(),
        'announced': announced,
      };

  factory PaymentItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final payerName = json['payerName'];
    final rawAmount = json['amount'];
    final rawCreatedAt = json['createdAt'];
    final amount = rawAmount is num ? rawAmount.toDouble() : double.nan;
    final createdAt = rawCreatedAt is String ? DateTime.tryParse(rawCreatedAt) : null;

    if (id is! String || id.isEmpty) {
      throw const FormatException('Payment id is missing or invalid.');
    }
    if (payerName is! String || payerName.trim().isEmpty) {
      throw const FormatException('Payment payer name is missing or invalid.');
    }
    if (!amount.isFinite || amount <= 0) {
      throw const FormatException('Payment amount is missing or invalid.');
    }
    if (createdAt == null) {
      throw const FormatException('Payment creation time is missing or invalid.');
    }

    final rawMethod = json['method'];
    final announced = json['announced'];
    return PaymentItem(
      id: id,
      payerName: payerName.trim(),
      method: PaymentMethod.fromCode(rawMethod is String ? rawMethod : 'YP'),
      amount: amount,
      createdAt: createdAt,
      announced: announced is bool ? announced : true,
    );
  }
}

class DateLabels {
  DateLabels._();

  static const months = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];
  static const monthsShort = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SET', 'OCT', 'NOV', 'DIC'];
  static const weekdaysShort = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
  static const weekdays = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

  static String _cap(String value) => '${value[0].toUpperCase()}${value.substring(1)}';

  static String longDate(DateTime date) {
    final local = date.toLocal();
    return '${_cap(weekdays[local.weekday - 1])} ${local.day} de ${_cap(months[local.month - 1])} ${local.year}';
  }

  static String monthYear(DateTime date) {
    final local = date.toLocal();
    return '${_cap(months[local.month - 1])} ${local.year}';
  }

  static String money(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final whole = parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final reverseIndex = whole.length - i;
      buffer.write(whole[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write(',');
    }
    return '${buffer.toString()}.${parts[1]}';
  }

  static DateTime local(DateTime date) => date.toLocal();

  static bool sameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  static bool sameMonth(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month;
  }

  static bool sameYear(DateTime a, int year) => a.toLocal().year == year;
}
