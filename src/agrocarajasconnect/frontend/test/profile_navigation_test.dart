import 'package:agrocarajas_connect_web/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpDemo(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const AgroCarajasApp());
}

void main() {
  testWidgets('seleciona e abre as três áreas de demonstração', (tester) async {
    await pumpDemo(tester, const Size(1200, 900));

    final accessButton = find.widgetWithText(FilledButton, 'Acessar área');
    expect(tester.widget<FilledButton>(accessButton).onPressed, isNull);

    for (final (label, heading, highlight, entry) in [
      ('Produtor', 'Minhas ofertas', '180 kg disponíveis', 'Banana-prata'),
      ('Comprador', 'Meus pedidos', '90 kg reservados', 'Aguardando frete'),
      (
        'Motorista',
        'Minhas viagens',
        '90 kg de carga prevista',
        'Eixo Cedere I',
      ),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(accessButton).onPressed, isNotNull);
      await tester.tap(accessButton);
      await tester.pumpAndSettle();
      expect(find.text(heading), findsOneWidget);
      expect(find.text(highlight), findsOneWidget);
      expect(find.text(entry), findsOneWidget);

      await tester.tap(find.text('Trocar perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Escolha seu perfil'), findsOneWidget);
    }
  });

  testWidgets('abre a área de motorista em tela estreita', (tester) async {
    await pumpDemo(tester, const Size(320, 640));

    final profile = find.text('Motorista');
    await tester.ensureVisible(profile);
    await tester.tap(profile);
    await tester.pumpAndSettle();

    final accessButton = find.text('Acessar área');
    await tester.ensureVisible(accessButton);
    await tester.tap(accessButton);
    await tester.pumpAndSettle();

    expect(find.text('Minhas viagens'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
