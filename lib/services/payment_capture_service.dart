import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/payment.dart';
import 'app_settings.dart';
import 'payment_store.dart';

/// Puente con el lector nativo de notificaciones de Android.
class PaymentCaptureService {
  PaymentCaptureService._();
  static final PaymentCaptureService instance = PaymentCaptureService._();

  static const _methods = MethodChannel('payspeaker/capture');
  static const _events = EventChannel('payspeaker/payments');

  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _events.receiveBroadcastStream().listen(_onNativePayment, onError: (e) {
      debugPrint('Captura de pagos: $e');
    });
    await syncSettings();
    await drainInbox();
  }

  Future<bool> isNotificationAccessGranted() async {
    try {
      return await _methods.invokeMethod<bool>('isNotificationAccessGranted') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openNotificationAccessSettings() async {
    try {
      await _methods.invokeMethod('openNotificationAccessSettings');
    } on MissingPluginException {
      // Solo existe en Android.
    }
  }

  Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      return await _methods.invokeMethod<bool>('isIgnoringBatteryOptimizations') ?? true;
    } on MissingPluginException {
      return true;
    }
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    try {
      await _methods.invokeMethod('requestIgnoreBatteryOptimizations');
    } on MissingPluginException {
      // Solo existe en Android.
    }
  }

  Future<void> syncSettings() async {
    final settings = AppSettings.instance;
    try {
      await _methods.invokeMethod('syncSettings', {
        'live': settings.liveServiceActive,
        'speechRate': settings.speechRate,
        'phraseId': settings.phraseId,
        'forceMaxVolume': settings.forceMaxVolume,
        'enabledWallets': settings.enabledWallets,
      });
    } on MissingPluginException {
      // Escritorio/tests.
    }
  }

  Future<void> drainInbox() async {
    try {
      final raw = await _methods.invokeMethod<List<dynamic>>('drainInbox') ?? [];
      for (final item in raw) {
        if (item is Map) await _ingest(Map<String, dynamic>.from(item));
      }
    } on MissingPluginException {
      // Escritorio/tests.
    }
  }

  void _onNativePayment(dynamic event) {
    if (event is Map) {
      _ingest(Map<String, dynamic>.from(event));
    }
  }

  Future<void> _ingest(Map<String, dynamic> map) async {
    try {
      final payment = PaymentItem.fromJson(map);
      await PaymentStore.instance.ingest(payment);
    } catch (e) {
      debugPrint('No se pudo guardar el pago capturado: $e');
    }
  }
}
