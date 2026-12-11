import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/remote/api_client.dart';
import '../sync/sync_view_model.dart';
import '../ui/widgets/content_list.dart';
import 'freight_forms.dart';
import 'freight_view_model.dart';

class FreightPanel extends StatelessWidget {
  const FreightPanel({
    super.key,
    required this.api,
    required this.sync,
    required this.isDriver,
  });

  final ApiClient api;
  final SyncViewModel sync;
  final bool isDriver;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => FreightViewModel(api, sync, isDriver: isDriver),
    child: const _FreightContent(),
  );
}

class _FreightContent extends StatelessWidget {
  const _FreightContent();

  @override
  Widget build(BuildContext context) {
    final freight = context.watch<FreightViewModel>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    freight.isDriver ? 'Minhas viagens' : 'Frete disponível',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: freight.refresh,
                  tooltip: 'Atualizar viagens',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (freight.isDriver)
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => PublishTripDialog(freight: freight),
                ),
                label: const Text('Publicar viagem'),
                icon: const Icon(Icons.add),
              ),
            const SizedBox(height: 8),
            ContentList<JsonObject>(
              future: freight.routes,
              emptyMessage: 'Nenhuma viagem programada neste momento.',
              onRetry: freight.refresh,
              itemBuilder: (route) =>
                  _RouteTile(route: route, freight: freight),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteTile extends StatelessWidget {
  const _RouteTile({required this.route, required this.freight});

  final JsonObject route;
  final FreightViewModel freight;

  @override
  Widget build(BuildContext context) {
    final routeId = route['id'] as int;
    final unit = route['unidade_carga'];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text("${route['nome_polo']} · #$routeId"),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_departureLabel(context, route['saida_prevista'] as String)),
          Text(
            "${route['volume_ocupado']} de ${route['capacidade_maxima']} $unit",
          ),
          Text("Custo da viagem R\$ ${route['custo_total_viagem']}"),
          if (!freight.isDriver && freight.hasPending(routeId))
            const Text('Vaga aguardando sincronização'),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      _ReservationsDialog(freight: freight, route: routeId),
                ),
                child: const Text('Reservas e rateio'),
              ),
              if (!freight.isDriver)
                TextButton(
                  onPressed: freight.hasPending(routeId)
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => ReserveFreightDialog(
                            freight: freight,
                            route: routeId,
                            unit: unit.toString(),
                          ),
                        ),
                  child: const Text('Solicitar vaga'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _departureLabel(BuildContext context, String rawDate) {
    final date = DateTime.parse(rawDate).toLocal();
    final locale = MaterialLocalizations.of(context);
    return '${locale.formatCompactDate(date)} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }
}

class _ReservationsDialog extends StatefulWidget {
  const _ReservationsDialog({required this.freight, required this.route});

  final FreightViewModel freight;
  final int route;

  @override
  State<_ReservationsDialog> createState() => _ReservationsDialogState();
}

class _ReservationsDialogState extends State<_ReservationsDialog> {
  late Future<List<JsonObject>> _reservations = widget.freight.reservations(
    widget.route,
  );

  void _refresh() {
    setState(() => _reservations = widget.freight.reservations(widget.route));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reservas e rateio'),
    content: SingleChildScrollView(
      child: ContentList<JsonObject>(
        future: _reservations,
        emptyMessage: 'Nenhuma vaga confirmada.',
        onRetry: _refresh,
        itemBuilder: (reservation) => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text("Pedido #${reservation['pedido_id']}"),
          subtitle: Text(
            "${reservation['volume_ocupado']} de carga · "
            "${reservation['status_vaga'] == 'VAGA_RESERVADA' ? 'Vaga confirmada' : 'Concluída'}",
          ),
          trailing: Text("R\$ ${reservation['valor_rateio'] ?? '—'}"),
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: _refresh, child: const Text('Atualizar')),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Fechar'),
      ),
    ],
  );
}
