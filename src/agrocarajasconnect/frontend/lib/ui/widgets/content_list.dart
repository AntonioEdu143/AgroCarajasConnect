import 'package:material_ui/material_ui.dart';

/// Shows explicit loading, empty and retry states for operational lists.
class ContentList<T> extends StatelessWidget {
  const ContentList({
    super.key,
    required this.future,
    required this.emptyMessage,
    required this.itemBuilder,
    required this.onRetry,
  });

  final Future<List<T>> future;
  final String emptyMessage;
  final Widget Function(T) itemBuilder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<T>>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return ListTile(
          title: const Text('Não foi possível atualizar a lista.'),
          trailing: TextButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        );
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) return Text(emptyMessage);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items.map(itemBuilder).toList(),
      );
    },
  );
}
