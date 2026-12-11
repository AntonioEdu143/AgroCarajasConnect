import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'profiles/models/demo_profile.dart';
import 'profiles/view_models/profile_area_view_model.dart';
import 'profiles/view_models/profile_selection_view_model.dart';
import 'profiles/views/profile_area_page.dart';
import 'profiles/views/profile_selection_page.dart';
import 'ui/app_theme.dart';
import 'ui/widgets/local_database_scope.dart';

void main() => runApp(const LocalDatabaseScope(child: AgroCarajasApp()));

class AgroCarajasApp extends StatelessWidget {
  const AgroCarajasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroCarajás Connect',
      theme: buildAppTheme(),
      routes: {
        for (final profile in DemoProfile.values)
          profile.demoRoute: (_) => Provider(
            create: (_) => ProfileAreaViewModel(profile),
            child: const ProfileAreaPage(),
          ),
      },
      home: ChangeNotifierProvider(
        create: (_) => ProfileSelectionViewModel(),
        child: const ProfileSelectionPage(),
      ),
    );
  }
}
