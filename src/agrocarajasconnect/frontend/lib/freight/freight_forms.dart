import 'package:material_ui/material_ui.dart';

import '../data/remote/api_client.dart';
import 'freight_view_model.dart';

String? _decimal(String raw, {bool allowZero = false}) {
  final normalized = raw.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(normalized)) return null;
  if (!allowZero && double.parse(normalized) <= 0) return null;
  return normalized;
}

class PublishTripDialog extends StatefulWidget {
  const PublishTripDialog({super.key, required this.freight});

  final FreightViewModel freight;

  @override
  State<PublishTripDialog> createState() => _PublishTripDialogState();
}

class _PublishTripDialogState extends State<PublishTripDialog> {
  late Future<(List<JsonObject>, List<JsonObject>)> _options = widget.freight
      .tripOptions();
  final _cost = TextEditingController();
  int? _axis;
  int? _vehicle;
  DateTime? _departure;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _cost.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _departure ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _departure == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(_departure!),
    );
    if (!mounted || time == null) return;
    setState(
      () => _departure = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _submit() async {
    final cost = _decimal(_cost.text, allowZero: true);
    final departure = _departure;
    if (_axis == null ||
        _vehicle == null ||
        departure == null ||
        cost == null) {
      setState(() => _error = 'Preencha o eixo, o veículo, a saída e o custo.');
      return;
    }
    if (!departure.isAfter(DateTime.now())) {
      setState(() => _error = 'Selecione um horário de saída no futuro.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.freight.publish(
        axis: _axis!,
        vehicle: _vehicle!,
        departure: departure,
        cost: cost,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Publicar viagem'),
    content: SingleChildScrollView(
      child: SizedBox(
        width: 380,
        child: FutureBuilder<(List<JsonObject>, List<JsonObject>)>(
          future: _options,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Não foi possível carregar os eixos e os veículos.',
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _options = widget.freight.tripOptions()),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              );
            }
            final (axes, vehicles) = snapshot.data!;
            if (axes.isEmpty || vehicles.isEmpty) {
              return const Text(
                'O piloto precisa de um eixo e de um veículo cadastrados.',
              );
            }
            final departure = _departure;
            final locale = MaterialLocalizations.of(context);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _axis,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Eixo rural'),
                  items: [
                    for (final axis in axes)
                      DropdownMenuItem(
                        value: axis['id'] as int,
                        child: Text(axis['nome_polo'].toString()),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _axis = value),
                ),
                DropdownButtonFormField<int>(
                  initialValue: _vehicle,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Veículo, capacidade e unidade',
                  ),
                  items: [
                    for (final vehicle in vehicles)
                      DropdownMenuItem(
                        value: vehicle['id'] as int,
                        child: Text(
                          "${vehicle['placa'] ?? vehicle['tipo_tracao']} · "
                          "${vehicle['capacidade_maxima']} ${vehicle['unidade_carga']}",
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _vehicle = value),
                ),
                TextField(
                  controller: _cost,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: 'Custo da viagem (R\$)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                TextButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(
                    departure == null
                        ? 'Selecionar saída'
                        : '${locale.formatCompactDate(departure)} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(departure))}',
                  ),
                ),
                if (_error != null) Text(_error!),
              ],
            );
          },
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _saving ? null : _submit,
        child: const Text('Publicar'),
      ),
    ],
  );
}

class ReserveFreightDialog extends StatefulWidget {
  const ReserveFreightDialog({
    super.key,
    required this.freight,
    required this.route,
    required this.unit,
  });

  final FreightViewModel freight;
  final int route;
  final String unit;

  @override
  State<ReserveFreightDialog> createState() => _ReserveFreightDialogState();
}

class _ReserveFreightDialogState extends State<ReserveFreightDialog> {
  late final _orders = widget.freight.loadOrders();
  final _volume = TextEditingController();
  int? _order;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _volume.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final volume = _decimal(_volume.text);
    if (_order == null || volume == null) {
      setState(
        () => _error = 'Selecione um pedido e informe um volume positivo.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.freight.reserve(
        route: widget.route,
        order: _order!,
        volume: volume,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vaga aguardando sincronização.')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Não foi possível guardar a solicitação.';
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Solicitar vaga'),
    content: SingleChildScrollView(
      child: SizedBox(
        width: 380,
        child: FutureBuilder<List<JsonObject>>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Text(
                'Conecte-se para carregar os pedidos pendentes.',
              );
            }
            final orders = snapshot.data!;
            if (orders.isEmpty) {
              return const Text('Nenhum pedido aguardando frete.');
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _order,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Pedido'),
                  items: [
                    for (final order in orders)
                      DropdownMenuItem(
                        value: order['id'] as int,
                        child: Text(
                          "Pedido #${order['id']} · ${order['ponto_recebimento']}",
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _order = value),
                ),
                TextField(
                  controller: _volume,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: 'Volume (${widget.unit})',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                if (_error != null) Text(_error!),
              ],
            );
          },
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _saving ? null : _submit,
        child: const Text('Enviar solicitação'),
      ),
    ],
  );
}
