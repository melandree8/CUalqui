import '../models/payment.dart';

class ParsedPayment {
  final String payerName;
  final PaymentMethod method;
  final double amount;

  const ParsedPayment({required this.payerName, required this.method, required this.amount});
}

/// Extrae pagador y monto de avisos de Yape, Plin y bancos peruanos.
/// Ignora transferencias que tú envías.
class PaymentParser {
  PaymentParser._();

  static const packages = {
    'com.bcp.innovacxion.yapeapp': PaymentMethod.yape,
    'com.bcp.bank.bcp': PaymentMethod.bcp,
    'com.bcp.bank.bcpapp': PaymentMethod.bcp,
    'pe.com.interbank.mobilebanking': PaymentMethod.interbank,
    'pe.com.interbank.mobile': PaymentMethod.interbank,
    'com.bbva.mobilepe': PaymentMethod.bbva,
    'com.bbva.bbvacontigo.pe': PaymentMethod.bbva,
    'com.bbva.walletpe': PaymentMethod.bbva,
    'pe.com.scotiabank.blpm.android.client': PaymentMethod.plin,
    'pe.com.scotiabank.android': PaymentMethod.plin,
    'com.banbif.mobilebanking': PaymentMethod.plin,
  };

  static const _blockedNames = {
    'pago',
    'yape',
    'plin',
    'abono',
    'cliente',
    'usuario',
    'transferencia',
    'confirmacion',
    'confirmación',
    'notificacion',
    'notificación',
    'seguridad',
    'movimiento',
    'un cliente',
    'un pago',
  };

  static final _outgoing = RegExp(
    r'yapeaste|plineaste|enviaste|transferiste|pagaste\s+a|env[ií]o\s+(exitoso|realizado)|transferencia\s+enviada',
    caseSensitive: false,
  );

  static final _amount = RegExp(
    r'(?:s\/\s*|pen\s*)(\d{1,6}(?:[.,]\d{1,2})?)|(\d{1,6}(?:[.,]\d{1,2})?)\s*soles?',
    caseSensitive: false,
  );

  static final _genericTitle = RegExp(
    r'confirmaci[oó]n\s+de\s+pago|pago\s+recibido|notificaci[oó]n|nuevo\s+(?:pago|movimiento)|abono\s+recibido|^yape$|^plin$',
    caseSensitive: false,
  );

  static final _namePatterns = [
    RegExp(
      r"([\p{L}][\p{L}*.''’\-]{0,40}(?:\s+[\p{L}*.''’\-]+){0,6})\s+te\s+envi[oó]",
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'([\p{L}][\p{L}*. ]{1,50}?)\s+te\s+yap(?:e?[oó]|i[oó])',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'recibiste\s+(?:un\s+)?(?:yape|plin|abono|pago|transferencia)\s+de\s+([\p{L}*. ]{2,50}?)(?:\s+por|\s+de\s+s|\s*$)',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'recibiste\s+s\/\s*\d[\d.,]*\s+de\s+([\p{L}*. ]{2,50}?)(?:\.|,|el\s+c[oó]d|$)',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'has\s+recibido.{0,40}?\s+de\s+([\p{L}*. ]{2,50}?)(?:\.|,|el\s+c[oó]d|$)',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'(?:yape|plin)\s+de\s+([\p{L}*. ]{2,50}?)\s+por',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'te\s+lleg[oó]\s+(?:un\s+)?(?:plin|yape|pago)\s+de\s+([\p{L}*. ]{2,50})',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'(?:abono|pago)\s+de\s+([\p{L}*. ]{2,50}?)\s+por',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'\bde\s+([\p{L}][\p{L}*. ]{1,50}?)\s+por\s+s\s*\/',
      caseSensitive: false,
      unicode: true,
    ),
    RegExp(
      r'\bde:\s*([\p{L}*. ]{2,50}?)(?:\n|$|\s+s\/)',
      caseSensitive: false,
      unicode: true,
    ),
  ];

  static bool isWatchedPackage(String packageName) =>
      packages.containsKey(packageName) || packageName.contains('yape') || packageName.contains('plin');

  static ParsedPayment? parse({required String packageName, required String title, required String body}) {
    final raw = _normalize('$title\n$body');
    if (raw.isEmpty) return null;
    if (_outgoing.hasMatch(raw)) return null;

    final amount = _parseAmount(raw);
    if (amount == null || amount <= 0) return null;

    final method = _methodFor(packageName, raw);
    final searchable = _stripNoise(raw);
    final name = _parseName(searchable) ??
        _parseName(raw) ??
        (_isPlausibleName(title) ? _cleanName(title) : 'un cliente');

    return ParsedPayment(payerName: name, method: method, amount: amount);
  }

  static PaymentMethod _methodFor(String packageName, String text) {
    if (RegExp(r'\bplin\b', caseSensitive: false).hasMatch(text)) return PaymentMethod.plin;
    if (RegExp(r'\byape', caseSensitive: false).hasMatch(text)) return PaymentMethod.yape;
    return packages[packageName] ?? PaymentMethod.yape;
  }

  static double? _parseAmount(String text) {
    final match = _amount.firstMatch(text);
    if (match == null) return null;
    final raw = (match.group(1) ?? match.group(2) ?? '').replaceAll(',', '.');
    return double.tryParse(raw);
  }

  static String? _parseName(String text) {
    for (final pattern in _namePatterns) {
      final match = pattern.firstMatch(text);
      final value = match?.group(1);
      if (value != null) {
        final cleaned = _cleanName(value);
        if (_isPlausibleName(cleaned)) return cleaned;
      }
    }
    return null;
  }

  static String _normalize(String value) {
    return value
        .replaceAll('\u00a0', ' ')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'el\s+c[oó]d(?:igo|\.)?\s+de\s+seguridad\s+es[:\s]*\d{3}', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _stripNoise(String value) {
    return value
        .replaceAll(RegExp(r'confirmaci[oó]n\s+de\s+pago[:.\s\-]*', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _cleanName(String value) {
    return value.replaceAll(RegExp(r'[¡!¿?:]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static bool _isPlausibleName(String value) {
    final cleaned = _cleanName(value);
    if (cleaned.length < 3) return false;
    final lower = cleaned.toLowerCase();
    if (_blockedNames.contains(lower)) return false;
    if (_looksLikeBrand(cleaned) || _genericTitle.hasMatch(cleaned)) return false;
    if (RegExp(r'\d').hasMatch(cleaned)) return false;
    if (lower.contains('soles') || lower.contains('seguridad')) return false;
    return true;
  }

  static bool _looksLikeBrand(String value) {
    final lower = value.toLowerCase();
    return lower.contains('yape') ||
        lower.contains('plin') ||
        lower.contains('bcp') ||
        lower.contains('interbank') ||
        lower.contains('bbva') ||
        lower.contains('scotiabank') ||
        lower.contains('payspeaker');
  }
}
