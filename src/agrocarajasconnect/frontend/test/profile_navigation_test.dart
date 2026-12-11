import 'package:agrocarajas_connect_web/auth/auth_view_model.dart';
import 'package:agrocarajas_connect_web/data/remote/api_client.dart';
import 'package:agrocarajas_connect_web/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SignupApi extends ApiClient {
  final paths = <String>[];
  JsonObject? lastBody;

  @override
  Future<List<JsonObject>> list(String path) async {
    paths.add(path);
    return [];
  }

  @override
  Future<Object?> post(String path, JsonObject body) async {
    paths.add(path);
    lastBody = body;
    throw const ApiException('CPF/CNPJ já cadastrado.', statusCode: 409);
  }
}

Future<void> pumpApp(WidgetTester tester, SignupApi api, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(api),
      child: const AgroCarajasApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> fill(WidgetTester tester, String label, String text) async {
  final input = field(label);
  await tester.ensureVisible(input);
  await tester.enterText(input, text);
}

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('links antigos de demonstração pedem autenticação', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/demonstracao/comprador';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await pumpApp(tester, SignupApi(), const Size(1200, 900));
    expect(field('CPF ou CNPJ'), findsOneWidget);
    expect(find.text('Criar perfil'), findsOneWidget);
    expect(find.text('Banana-prata'), findsNothing);
  });

  testWidgets('cadastro móvel envia perfil e primeiro veículo à API', (
    tester,
  ) async {
    final api = SignupApi();
    await pumpApp(tester, api, const Size(390, 800));
    await tapText(tester, 'Criar perfil');
    await fill(tester, 'Nome completo', 'Motorista Teste');
    await fill(tester, 'CPF ou CNPJ', '123.456.789-01');
    await tapText(tester, 'Tipo de perfil');
    await tapText(tester, 'Motorista');
    await fill(tester, 'Nome do polo rural', 'Polo de teste');
    await fill(tester, 'Capacidade de carga (kg)', '150,50');
    await fill(tester, 'Senha', 'SenhaTeste321');
    await fill(tester, 'Confirme a senha', 'SenhaTeste321');
    await tapText(tester, 'Cadastrar perfil');

    expect(api.paths, ['/cadastro/eixos', '/perfis']);
    expect(api.lastBody, {
      'nome': 'Motorista Teste',
      'cpf_cnpj': '12345678901',
      'senha': 'SenhaTeste321',
      'perfil': 'MOTORISTA_FRETEIRO',
      'novo_eixo': 'Polo de teste',
      'veiculo': {'tipo_tracao': '4x2', 'capacidade_maxima': '150.50'},
    });
    expect(find.text('CPF/CNPJ já cadastrado.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
