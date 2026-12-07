import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Datos del comercio, PIN y preferencias de voz/seguridad persistidos en el dispositivo.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const speechRates = [0.75, 1.0, 1.5];

  static const businessTypes = [
    'Bodega / Tienda',
    'Minimarket',
    'Restaurante / Cafetería',
    'Farmacia / Botica',
    'Ferretería',
    'Salón / Servicios',
    'Otro comercio',
  ];

  static const _kRegistered = 'registered';
  static const _kBusinessName = 'business_name';
  static const _kBusinessType = 'business_type';
  static const _kManagerName = 'manager_name';
  static const _kPin = 'pin';
  static const _kBiometric = 'biometric_enabled';
  static const _kSpeechRate = 'speech_rate';
  static const _kPhraseId = 'phrase_id';
  static const _kMaxVolume = 'force_max_volume';
  static const _kLiveService = 'live_service';
  static const _kProActive = 'pro_active';
  static const _kEnabledWallets = 'enabled_wallets';
  static const _kDarkTheme = 'dark_theme';

  static const defaultWalletCodes = ['YP', 'PL', 'BCP', 'IB', 'BB'];

  late SharedPreferences _prefs;

  bool isRegistered = false;
  String businessName = '';
  String businessType = 'Bodega / Tienda';
  String managerName = '';
  String _pin = '';
  bool biometricEnabled = false;
  double speechRate = 1.0;
  String phraseId = 'standard';
  bool forceMaxVolume = true;
  bool liveServiceActive = true;
  bool isProActive = false;
  List<String> enabledWallets = List.from(defaultWalletCodes);
  bool isDarkTheme = false;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    isRegistered = _prefs.getBool(_kRegistered) ?? false;
    businessName = _prefs.getString(_kBusinessName) ?? businessName;
    businessType = _prefs.getString(_kBusinessType) ?? businessType;
    managerName = _prefs.getString(_kManagerName) ?? managerName;
    _pin = _prefs.getString(_kPin) ?? '';
    biometricEnabled = _prefs.getBool(_kBiometric) ?? false;
    final storedRate = _prefs.getDouble(_kSpeechRate) ?? 1.0;
    speechRate = speechRates.contains(storedRate) ? storedRate : 1.0;
    phraseId = _prefs.getString(_kPhraseId) ?? phraseId;
    forceMaxVolume = _prefs.getBool(_kMaxVolume) ?? true;
    liveServiceActive = _prefs.getBool(_kLiveService) ?? true;
    isProActive = _prefs.getBool(_kProActive) ?? false;
    enabledWallets = _prefs.getStringList(_kEnabledWallets) ?? List.from(defaultWalletCodes);
    isDarkTheme = _prefs.getBool(_kDarkTheme) ?? false;
  }

  bool verifyPin(String candidate) => _pin.isNotEmpty && candidate == _pin;

  Future<void> register({
    required String businessName,
    required String businessType,
    required String managerName,
    required String pin,
  }) async {
    this.businessName = businessName;
    this.businessType = businessType;
    this.managerName = managerName;
    _pin = pin;
    isRegistered = true;
    await Future.wait([
      _prefs.setString(_kBusinessName, businessName),
      _prefs.setString(_kBusinessType, businessType),
      _prefs.setString(_kManagerName, managerName),
      _prefs.setString(_kPin, pin),
      _prefs.setBool(_kRegistered, true),
    ]);
    notifyListeners();
  }

  Future<void> updateBusiness({
    required String businessName,
    required String businessType,
    required String managerName,
  }) async {
    this.businessName = businessName;
    this.businessType = businessType;
    this.managerName = managerName;
    await Future.wait([
      _prefs.setString(_kBusinessName, businessName),
      _prefs.setString(_kBusinessType, businessType),
      _prefs.setString(_kManagerName, managerName),
    ]);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _pin = pin;
    await _prefs.setString(_kPin, pin);
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool value) async {
    biometricEnabled = value;
    await _prefs.setBool(_kBiometric, value);
    notifyListeners();
  }

  Future<void> setSpeechRate(double value) async {
    speechRate = value;
    await _prefs.setDouble(_kSpeechRate, value);
    notifyListeners();
  }

  Future<void> setPhraseId(String value) async {
    phraseId = value;
    await _prefs.setString(_kPhraseId, value);
    notifyListeners();
  }

  Future<void> setForceMaxVolume(bool value) async {
    forceMaxVolume = value;
    await _prefs.setBool(_kMaxVolume, value);
    notifyListeners();
  }

  Future<void> setLiveServiceActive(bool value) async {
    liveServiceActive = value;
    await _prefs.setBool(_kLiveService, value);
    notifyListeners();
  }

  Future<void> setProActive(bool value) async {
    isProActive = value;
    await _prefs.setBool(_kProActive, value);
    notifyListeners();
  }

  Future<void> setDarkTheme(bool value) async {
    isDarkTheme = value;
    await _prefs.setBool(_kDarkTheme, value);
    notifyListeners();
  }

  bool isWalletEnabled(String code) => enabledWallets.contains(code);

  Future<void> setWalletEnabled(String code, bool enabled) async {
    if (enabled) {
      if (!enabledWallets.contains(code)) enabledWallets = [...enabledWallets, code];
    } else {
      enabledWallets = enabledWallets.where((c) => c != code).toList();
    }
    await _prefs.setStringList(_kEnabledWallets, enabledWallets);
    notifyListeners();
  }
}
