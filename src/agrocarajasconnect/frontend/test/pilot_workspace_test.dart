import 'package:agrocarajas_connect_web/profiles/models/account_profile.dart';
import 'package:agrocarajas_connect_web/profiles/views/components/pilot_section.dart';
import 'package:agrocarajas_connect_web/profiles/views/components/pilot_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder menu(PilotSection section) =>
    find.byKey(ValueKey('menu-${section.name}'));

Future<void> pumpWorkspace(
  WidgetTester tester,
  AccountProfile profile,
  Size size,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: PilotWorkspace(
        name: 'Maria Silva',
        profile: profile,
        onLogout: () {},
        sectionBuilder: (_, section) => section == PilotSection.offers
            ? TextFormField(
                decoration: const InputDecoration(labelText: 'Rascunho'),
              )
            : Text('Conteúdo de ${section.name}'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menu fixo separa o painel do comprador das funções de campo', (
    tester,
  ) async {
    await pumpWorkspace(
      tester,
      AccountProfile.comprador,
      const Size(1440, 900),
    );

    expect(find.byTooltip('Abrir menu'), findsNothing);
    expect(menu(PilotSection.catalog).hitTestable(), findsOneWidget);
    expect(menu(PilotSection.offers), findsNothing);
    expect(menu(PilotSection.roads), findsNothing);
    expect(find.text('Olá, Maria'), findsOneWidget);

    await tester.tap(menu(PilotSection.catalog));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ListTile>(menu(PilotSection.catalog)).selected,
      isTrue,
    );
    expect(find.text('Conteúdo de catalog').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu móvel preserva o rascunho ao navegar e redimensionar', (
    tester,
  ) async {
    await pumpWorkspace(tester, AccountProfile.produtor, const Size(350, 720));
    expect(menu(PilotSection.offers).hitTestable(), findsNothing);

    Future<void> select(PilotSection section) async {
      await tester.tap(find.byTooltip('Abrir menu'));
      await tester.pumpAndSettle();
      await tester.tap(menu(section));
      await tester.pumpAndSettle();
    }

    await select(PilotSection.offers);
    await tester.enterText(find.byType(TextFormField), 'Abóbora');
    await select(PilotSection.freight);
    expect(find.text('Conteúdo de freight').hitTestable(), findsOneWidget);
    await select(PilotSection.offers);
    expect(find.text('Abóbora').hitTestable(), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Abrir menu'), findsNothing);
    expect(tester.widget<ListTile>(menu(PilotSection.offers)).selected, isTrue);
    expect(find.text('Abóbora').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
