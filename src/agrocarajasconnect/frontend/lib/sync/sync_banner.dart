import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'sync_view_model.dart';

class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncViewModel>();
    if (sync.pending.isEmpty && !sync.running && sync.error == null) {
      return const SizedBox.shrink();
    }
    return Card(
      child: ListTile(
        title: Text(
          sync.running
              ? 'Sincronizando…'
              : '${sync.pending.length} operações aguardando sincronização',
        ),
        subtitle: sync.error == null ? null : Text(sync.error!),
        trailing: TextButton(
          onPressed: sync.running ? null : () => unawaited(sync.syncNow()),
          child: const Text('Sincronizar agora'),
        ),
      ),
    );
  }
}
