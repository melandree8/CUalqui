import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:payspeaker/cambiar_pin.dart';
import 'package:payspeaker/main.dart';
import 'package:payspeaker/models/payment.dart';
import 'package:payspeaker/services/app_settings.dart';
import 'package:payspeaker/services/payment_parser.dart';
import 'package:payspeaker/services/payment_store.dart';
import 'package:payspeaker/services/tts_service.dart';
import 'package:payspeaker/theme/app_theme.dart';

Future<void> _tapDigits(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.text(d).last);
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.instance.load();
    await PaymentStore.instance.load();
  });

  testWidgets('Splash muestra la marca y el botón Iniciar', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('PaySpeaker'), findsOneWidget);
    expect(find.text('Iniciar'), findsOneWidget);
  });

  testWidgets('Cambiar PIN valida el actual y guarda el nuevo', (tester) async {
    await AppSettings.instance.register(
      businessName: 'Bodega Test',
      businessType: 'Bodega / Tienda',
      managerName: 'Ana',
      pin: '8421',
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const CambiarPin()));
    expect(find.text('Ingresa tu PIN actual'), findsOneWidget);

    await _tapDigits(tester, '1111');
    expect(find.text('El PIN actual no es correcto.'), findsOneWidget);

    await _tapDigits(tester, '8421');
    expect(find.text('Crea tu nuevo PIN'), findsOneWidget);

    await _tapDigits(tester, '2580');
    expect(find.text('Confirma tu nuevo PIN'), findsOneWidget);

    await _tapDigits(tester, '2580');
    expect(AppSettings.instance.verifyPin('2580'), isTrue);
    expect(AppSettings.instance.verifyPin('8421'), isFalse);
  });

  test('Montos se leen en soles y céntimos', () {
    expect(TtsService.spokenAmount(35), '35 soles');
    expect(TtsService.spokenAmount(1), '1 sol');
    expect(TtsService.spokenAmount(18.5), '18 soles con 50 céntimos');
    expect(TtsService.spokenAmount(0.10), '10 céntimos');
  });

  test('El comercio y los pagos reales se persisten', () async {
    await AppSettings.instance.register(
      businessName: 'Bodega Los Andes',
      businessType: 'Bodega / Tienda',
      managerName: 'Ana Quispe',
      pin: '2580',
    );
    await PaymentStore.instance.add(
      payerName: 'María Huamán',
      method: PaymentMethod.yape,
      amount: 25.5,
    );

    await AppSettings.instance.load();
    await PaymentStore.instance.load();

    expect(AppSettings.instance.businessName, 'Bodega Los Andes');
    expect(AppSettings.instance.managerName, 'Ana Quispe');
    expect(AppSettings.instance.verifyPin('2580'), isTrue);
    expect(PaymentStore.instance.payments, hasLength(1));
    expect(PaymentStore.instance.payments.first.payerName, 'María Huamán');
    expect(PaymentStore.instance.payments.first.amount, 25.5);
  });

  test('El parser lee Yape y Plin recibidos e ignora los envíos', () {
    final yape = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: '¡Te yapearon!',
      body: 'María Huamán te envió S/ 25.50',
    );
    expect(yape?.payerName, 'María Huamán');
    expect(yape?.amount, 25.50);
    expect(yape?.method, PaymentMethod.yape);

    final currentYape = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: 'Confirmación de Pago',
      body: 'María F. te envió un pago por S/ 25.50. El cód. de seguridad es: 123',
    );
    expect(currentYape?.payerName, 'María F.');
    expect(currentYape?.amount, 25.50);

    final maskedYape = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: 'Confirmación de Pago',
      body: 'Iris Rod* te envió un pago por S/ 0.2. El cód. de seguridad es: 138',
    );
    expect(maskedYape?.payerName, 'Iris Rod*');
    expect(maskedYape?.amount, 0.2);
    expect(TtsService.spokenName('Iris Rod*'), 'Iris Rod');

    final yapeInTitle = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: 'Confirmación de pago. Juan Pérez te envió un pago por 400 soles peruanos.',
      body: '',
    );
    expect(yapeInTitle?.payerName, 'Juan Pérez');
    expect(yapeInTitle?.amount, 400);

    final noName = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: 'Confirmación de Pago',
      body: 'S/ 0.10',
    );
    expect(noName?.payerName, 'un cliente');
    expect(noName?.amount, 0.10);

    final plin = PaymentParser.parse(
      packageName: 'pe.com.interbank.mobilebanking',
      title: 'Plin',
      body: 'Recibiste un Plin de Carlos Mendoza por S/ 18',
    );
    expect(plin?.payerName, 'Carlos Mendoza');
    expect(plin?.amount, 18);
    expect(plin?.method, PaymentMethod.plin);

    final sent = PaymentParser.parse(
      packageName: 'com.bcp.innovacxion.yapeapp',
      title: 'Yape',
      body: 'Yapeaste a Ana S/ 10.00',
    );
    expect(sent, isNull);
  });

  test('El formato de frase sigue la configuración guardada', () async {
    await AppSettings.instance.setPhraseId('abono');
    expect(
      TtsService.instance.buildPaymentPhrase('Juan Pérez', 25),
      'Abono confirmado: 25 soles de Juan Pérez',
    );
  });
}
