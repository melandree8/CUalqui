import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'app_settings.dart';

class PhraseFormat {
  final String id;
  final String label;
  final String Function(String name, String amount) _build;

  const PhraseFormat(this.id, this.label, this._build);

  String build(String name, String amount) => _build(name, amount);
}

/// Motor de voz único de la app. Lee la velocidad, frase y volumen desde [AppSettings].
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  static const _preferredLanguages = ['es-PE', 'es-US', 'es-419', 'es-MX', 'es-ES'];

  /// flutter_tts usa 0.5 como velocidad "normal" en Android e iOS.
  static const _engineNormalRate = 0.5;

  static final phraseFormats = [
    PhraseFormat(
      'standard',
      '"Pago recibido de [Nombre] por [Monto] Soles"',
      (name, amount) => 'Pago recibido de $name por $amount',
    ),
    PhraseFormat(
      'yapeo',
      '"Yapeo recibido de [Nombre], [Monto] Soles"',
      (name, amount) => 'Yapeo recibido de $name, $amount',
    ),
    PhraseFormat(
      'abono',
      '"Abono confirmado: [Monto] Soles de [Nombre]"',
      (name, amount) => 'Abono confirmado: $amount de $name',
    ),
  ];

  final FlutterTts _tts = FlutterTts();
  final AppSettings _settings = AppSettings.instance;
  final ValueNotifier<bool> isSpeaking = ValueNotifier(false);

  Future<void>? _initFuture;
  String? activeLanguage;

  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      _tts.setStartHandler(() => isSpeaking.value = true);
      _tts.setCompletionHandler(() => isSpeaking.value = false);
      _tts.setCancelHandler(() => isSpeaking.value = false);
      _tts.setErrorHandler((_) => isSpeaking.value = false);

      for (final lang in _preferredLanguages) {
        if (await _tts.isLanguageAvailable(lang) == true) {
          await _tts.setLanguage(lang);
          activeLanguage = lang;
          break;
        }
      }
      await _tts.setPitch(1.0);
      await applySettings();
    } catch (e) {
      debugPrint('TTS no disponible: $e');
    }
  }

  Future<void> applySettings() async {
    await _tts.setSpeechRate(_engineNormalRate * _settings.speechRate);
    await _tts.setVolume(_settings.forceMaxVolume ? 1.0 : 0.7);
  }

  PhraseFormat get currentFormat => phraseFormats.firstWhere(
        (f) => f.id == _settings.phraseId,
        orElse: () => phraseFormats.first,
      );

  /// "35 soles", "1 sol", "18 soles con 50 céntimos".
  static String spokenAmount(double amount) {
    final totalCents = (amount * 100).round();
    final soles = totalCents ~/ 100;
    final cents = totalCents % 100;
    if (soles == 0) return '$cents céntimos';
    final solesText = soles == 1 ? '1 sol' : '$soles soles';
    return cents == 0 ? solesText : '$solesText con $cents céntimos';
  }

  static String spokenName(String payerName) =>
      payerName.replaceAll('*', '').replaceAll(RegExp(r'\s+'), ' ').trim();

  String buildPaymentPhrase(String payerName, double amount, {PhraseFormat? format}) =>
      (format ?? currentFormat).build(spokenName(payerName), spokenAmount(amount));

  Future<void> speak(String text) async {
    await init();
    try {
      await _tts.stop();
      await applySettings();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Error al reproducir voz: $e');
    }
  }

  Future<void> speakPayment(String payerName, double amount) =>
      speak(buildPaymentPhrase(payerName, amount));

  Future<void> speakSample() => speakPayment('Juan Pérez', 25);

  Future<void> stop() async {
    await _tts.stop();
    isSpeaking.value = false;
  }
}
