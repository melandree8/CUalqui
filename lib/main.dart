import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pin_login.dart';
import 'register.dart';
import 'services/app_settings.dart';
import 'services/payment_capture_service.dart';
import 'services/payment_store.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  await PaymentStore.instance.load();
  await PaymentCaptureService.instance.start();
  TtsService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        final palette = AppSettings.instance.isDarkTheme ? AppPalette.dark : AppPalette.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayFor(palette),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'PaySpeaker',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: AppSettings.instance.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _start(BuildContext context) {
    final registered = AppSettings.instance.isRegistered;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => registered ? const PinLogin() : const Register()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Image.asset(
                'assets/images/splash_waveform.png',
                width: double.infinity,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppColors.softMintBg,
                  borderRadius: AppRadius.pillRadius,
                ),
                child: const Text(
                  'LECTOR DE PAGOS POR VOZ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('PaySpeaker', style: AppTextStyles.display),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Cuando te yapearon, lo oyes al instante. Incluso con la pantalla apagada.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textGrey, height: 1.45, letterSpacing: -0.1),
              ),
              const Spacer(flex: 3),
              Image.asset(
                'assets/images/splash_equalizer.png',
                height: 45,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              PrimaryButton(text: 'Iniciar', onPressed: () => _start(context)),
            ],
          ),
        ),
      ),
    );
  }
}
