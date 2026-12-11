import 'package:material_ui/material_ui.dart';

import '../../data/remote/api_client.dart';
import '../view_models/harvest_authorization_view_model.dart';
import 'traffic_cache.dart';

class TrafficLight extends StatefulWidget {
  const TrafficLight({
    super.key,
    required this.api,
    required this.eixoId,
    this.syncRevision = 0,
  });

  final ApiClient api;
  final int? eixoId;
  final int syncRevision;

  @override
  State<TrafficLight> createState() => _TrafficLightState();
}

class _TrafficLightState extends State<TrafficLight> {
  Map<String, Object?>? _status;
  bool _loading = false;
  bool _offline = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant TrafficLight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eixoId != widget.eixoId) {
      _status = null;
      _load();
    } else if (oldWidget.syncRevision != widget.syncRevision) {
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.eixoId;
    final request = ++_request;
    if (id == null) return;
    setState(() {
      _status ??= readTrafficCache(id);
      _loading = true;
      _offline = false;
    });
    try {
      final response = await HarvestAuthorizationViewModel(widget.api)
          .loadTraffic(id);
      if (!mounted || request != _request) return;
      saveTrafficCache(id, response);
      setState(() => _status = response);
    } catch (_) {
      if (mounted && request == _request) setState(() => _offline = true);
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.eixoId == null) return const SizedBox.shrink();
    final status = _status;
    final (name, color, icon) = switch (status?['cor']) {
      'VERDE' => ('Verde', Colors.green, Icons.check_circle_outline),
      'AMARELO' => ('Amarelo', Colors.orange, Icons.warning_amber),
      'VERMELHO' => ('Vermelho', Colors.red, Icons.block),
      _ => ('Desconhecido', Colors.grey, Icons.help_outline),
    };
    final reason = status?['motivo'];
    final timestamp = _localDate(status?['atualizado_em']);
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('Semáforo: $name'),
            leading: Icon(icon, color: color),
            subtitle: Text(
              [
                if (reason != null) '$reason',
                if (_offline) 'Consulta indisponível no momento.',
                if (timestamp != null) 'Última atualização: $timestamp',
              ].join('\n'),
            ),
            trailing: IconButton(
              tooltip: 'Atualizar semáforo',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

class HarvestAuthorization extends StatefulWidget {
  const HarvestAuthorization({
    super.key,
    required this.api,
    required this.orderId,
  });

  final ApiClient api;
  final int orderId;

  @override
  State<HarvestAuthorization> createState() => _HarvestAuthorizationState();
}

class _HarvestAuthorizationState extends State<HarvestAuthorization> {
  late Future<Map<String, Object?>> _authorization = _load();

  Future<JsonObject> _load() =>
      HarvestAuthorizationViewModel(widget.api)
          .loadAuthorization(widget.orderId);

  @override
  void didUpdateWidget(covariant HarvestAuthorization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.orderId != oldWidget.orderId) _authorization = _load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _authorization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        final authorization = snapshot.data;
        if (authorization == null) {
          return ListTile(
            title: const Text('Autorização de colheita indisponível.'),
            trailing: IconButton(
              tooltip: 'Consultar novamente',
              onPressed: () => setState(() => _authorization = _load()),
              icon: const Icon(Icons.refresh),
            ),
          );
        }

        final approved = authorization['colheita_autorizada'] == true;
        final reason = authorization['motivo']?.toString();
        final deadline = _localDate(authorization['janela_limite_embarque']);
        final items = (authorization['itens'] as List?)?.whereType<Map>() ?? [];
        return ListTile(
          leading: Icon(approved ? Icons.verified_outlined : Icons.schedule),
          title: Text(
            approved ? 'Colheita autorizada' : 'Aguardando autorização',
          ),
          subtitle: Text(
            [
              if (reason != null && reason.isNotEmpty) reason,
              if (approved && deadline != null) 'Embarque até $deadline',
              if (approved) ...[
                for (final item in items)
                  '${item['nome_item']} · ${item['quantidade']} ${item['unidade_medida']}',
              ],
            ].join('\n'),
          ),
          trailing: IconButton(
            tooltip: 'Atualizar autorização',
            onPressed: () => setState(() => _authorization = _load()),
            icon: const Icon(Icons.refresh),
          ),
        );
      },
    );
  }
}

String? _localDate(Object? timestamp) {
  final date = DateTime.tryParse(timestamp?.toString() ?? '')?.toLocal();
  if (date == null) return null;
  String pad(int part) => part.toString().padLeft(2, '0');
  return '${pad(date.day)}/${pad(date.month)} ${pad(date.hour)}:${pad(date.minute)}';
}
