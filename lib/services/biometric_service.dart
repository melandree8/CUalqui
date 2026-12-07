import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

enum BiometricResult {
  success,
  failed,
  cancelled,
  notAvailable,
  notEnrolled,
  lockedOut,
}

class BiometricService {
  BiometricService._();
  static final BiometricService instance = BiometricService._();

  final LocalAuthentication _auth = LocalAuthentication();

  /// True si el equipo tiene sensor y al menos una huella/rostro registrado.
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      if (!canCheck || !supported) return false;
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  Future<BiometricResult> authenticate({required String reason}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'PaySpeaker',
            signInHint: 'Toca el sensor de huella',
            cancelButton: 'Cancelar',
          ),
        ],
      );
      return ok ? BiometricResult.success : BiometricResult.failed;
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
        case LocalAuthExceptionCode.userRequestedFallback:
          return BiometricResult.cancelled;
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
          return BiometricResult.notEnrolled;
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
        case LocalAuthExceptionCode.uiUnavailable:
          return BiometricResult.notAvailable;
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          return BiometricResult.lockedOut;
        default:
          return BiometricResult.failed;
      }
    } on PlatformException {
      return BiometricResult.notAvailable;
    }
  }

  static String messageFor(BiometricResult result) {
    switch (result) {
      case BiometricResult.success:
        return 'Identidad verificada correctamente.';
      case BiometricResult.failed:
        return 'No se pudo verificar la huella. Inténtalo de nuevo.';
      case BiometricResult.cancelled:
        return 'Verificación cancelada.';
      case BiometricResult.notAvailable:
        return 'Este dispositivo no tiene sensor biométrico disponible.';
      case BiometricResult.notEnrolled:
        return 'No hay huellas registradas. Agrega una en los ajustes de seguridad de Android.';
      case BiometricResult.lockedOut:
        return 'Demasiados intentos. Desbloquea tu teléfono e inténtalo más tarde.';
    }
  }
}
