import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/local/local_database.dart';
import '../../data/local/open_local_database_unsupported.dart'
    if (dart.library.js_interop) '../../data/local/open_local_database_web.dart';
import '../app_theme.dart';

class LocalDatabaseScope extends StatefulWidget {
  const LocalDatabaseScope({super.key, required this.child});

  final Widget child;

  @override
  State<LocalDatabaseScope> createState() => _LocalDatabaseScopeState();
}

class _LocalDatabaseScopeState extends State<LocalDatabaseScope> {
  late final Future<LocalDatabase> _database = openLocalDatabase();

  @override
  void dispose() {
    unawaited(_database.then((database) => database.close(), onError: (_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<LocalDatabase>(
    future: _database,
    builder: (context, snapshot) {
      final database = snapshot.data;
      if (database != null) {
        return Provider<LocalDatabase>.value(
          value: database,
          child: widget.child,
        );
      }

      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgroCarajás Connect',
        theme: buildAppTheme(),
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Não foi possível abrir o armazenamento local. '
                      'Verifique se o navegador permite armazenar dados '
                      'neste site e recarregue a página.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : const CircularProgressIndicator(
                    semanticsLabel: 'Preparando o armazenamento local',
                  ),
          ),
        ),
      );
    },
  );
}
