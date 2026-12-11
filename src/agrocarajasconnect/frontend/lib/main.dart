import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'auth/auth_view_model.dart';
import 'auth/registration_page.dart';
import 'profiles/models/account_profile.dart';
import 'profiles/views/pilot_area_page.dart';
import 'ui/app_theme.dart';
import 'ui/widgets/local_database_scope.dart';

void main() => runApp(
  LocalDatabaseScope(
    child: ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: const AgroCarajasApp(),
    ),
  ),
);

class AgroCarajasApp extends StatelessWidget {
  const AgroCarajasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroCarajás Connect',
      theme: buildAppTheme(),
      routes: {
        '/cadastro': (_) => const RegistrationPage(),
        '/demonstracao': (_) => const PilotAreaPage(),
        for (final profile in AccountProfile.values)
          profile.route: (_) => PilotAreaPage(expectedProfile: profile),
        for (final profile in AccountProfile.values)
          '/demonstracao/${profile.name}': (_) =>
              PilotAreaPage(expectedProfile: profile),
      },
      home: const PilotAreaPage(),
    );
  }
}
