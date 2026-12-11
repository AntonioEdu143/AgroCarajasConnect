import 'package:material_ui/material_ui.dart';

import '../../data/remote/api_client.dart';
import '../view_models/road_conditions_view_model.dart';
import 'road_media.dart';

const _types = {
  'ATOLEIRO_LEVE': 'Atolamento leve',
  'ATOLEIRO_CRITICO': 'Atolamento crítico',
  'PONTE_DANIFICADA': 'Ponte danificada',
  'QUEDA_BARREIRA': 'Queda de barreira',
  'ALAGAMENTO': 'Alagamento',
};

const _levels = {
  'LIVRE': 'Livre',
  'PASSA_4X4': 'Somente 4×4',
  'INTERDITADO': 'Interditada',
};

class RoadConditions extends StatefulWidget {
  const RoadConditions({
    super.key,
    required this.api,
    required this.eixoId,
    required this.queueReport,
    this.syncRevision = 0,
  });

  final ApiClient api;
  final int? eixoId;
  final int syncRevision;
  final Future<void> Function(Map<String, Object?>) queueReport;

  @override
  State<RoadConditions> createState() => _RoadConditionsState();
}

class _RoadConditionsState extends State<RoadConditions> {
  final _form = GlobalKey<FormState>();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  String _type = _types.keys.first;
  String _level = _levels.keys.first;
  String? _photo;
  String? _message;
  bool _saving = false;
  bool _capturing = false;
  bool _locating = false;
  late Future<List<Map<String, Object?>>> _reports = _loadReports();

  RoadConditionsViewModel get _viewModel => RoadConditionsViewModel(
    api: widget.api,
    eixoId: widget.eixoId,
    queueReport: widget.queueReport,
  );

  Future<List<JsonObject>> _loadReports() => _viewModel.loadReports();

  @override
  void didUpdateWidget(covariant RoadConditions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eixoId != widget.eixoId ||
        oldWidget.syncRevision != widget.syncRevision) {
      _reports = _loadReports();
    }
  }

  @override
  void dispose() {
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  double? _coordinate(String value) =>
      double.tryParse(value.replaceAll(',', '.'));

  String? _validateCoordinate(String? value, int limit) {
    final coordinate = _coordinate(value ?? '');
    return coordinate != null &&
            coordinate.isFinite &&
            coordinate.abs() <= limit
        ? null
        : 'Informe uma coordenada entre -$limit e $limit.';
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final location = await locateRoadReport();
      if (!mounted) return;
      _latitude.text = location.latitude.toStringAsFixed(6);
      _longitude.text = location.longitude.toStringAsFixed(6);
      setState(() => _message = null);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _message = 'Localização indisponível. Permita o GPS ou informe as coordenadas manualmente.',
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _capture() async {
    setState(() => _capturing = true);
    try {
      final photo = await takeRoadPhoto();
      if (mounted && photo != null) setState(() => _photo = photo);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Não foi possível preparar a foto. Escolha outra imagem.',
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _save() async {
    final eixoId = widget.eixoId;
    if (eixoId == null || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _viewModel.report(
        id: createRoadReportId(),
        type: _type,
        accessibility: _level,
        latitude: _coordinate(_latitude.text)!,
        longitude: _coordinate(_longitude.text)!,
        photo: _photo,
      );
      if (!mounted) return;
      setState(() {
        _message = 'Ocorrência salva. A fila enviará o registro quando houver conexão.';
        _photo = null;
        _reports = _loadReports();
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Não foi possível salvar a ocorrência neste dispositivo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text('Ocorrências na vicinal'),
      childrenPadding: const EdgeInsets.all(16),
      children: [
        if (widget.eixoId == null)
          const Text('Selecione um eixo rural para registrar a ocorrência.')
        else
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de ocorrência',
                  ),
                  items: [
                    for (final MapEntry(key: code, value: label)
                        in _types.entries)
                      DropdownMenuItem(value: code, child: Text(label)),
                  ],
                  onChanged: (value) => setState(() => _type = value ?? _type),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _level,
                  decoration: const InputDecoration(
                    labelText: 'Trafegabilidade',
                  ),
                  items: [
                    for (final MapEntry(key: code, value: label)
                        in _levels.entries)
                      DropdownMenuItem(value: code, child: Text(label)),
                  ],
                  onChanged: (value) =>
                      setState(() => _level = value ?? _level),
                ),
                TextFormField(
                  controller: _latitude,
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  validator: (value) => _validateCoordinate(value, 90),
                ),
                TextFormField(
                  controller: _longitude,
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  validator: (value) => _validateCoordinate(value, 180),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _locating ? null : _locate,
                      icon: const Icon(Icons.my_location),
                      label: Text(_locating ? 'Buscando GPS…' : 'Usar GPS'),
                    ),
                    TextButton.icon(
                      onPressed: _capturing ? null : _capture,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(
                        _photo == null ? 'Adicionar foto' : 'Trocar foto',
                      ),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('Salvar ocorrência'),
                ),
                if (_message case final message?)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Semantics(liveRegion: true, child: Text(message)),
                  ),
              ],
            ),
          ),
        FutureBuilder(
          future: _reports,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListTile(
                title: const Text('Lista de ocorrências indisponível.'),
                trailing: IconButton(
                  tooltip: 'Atualizar ocorrências',
                  onPressed: () => setState(() => _reports = _loadReports()),
                  icon: const Icon(Icons.refresh),
                ),
              );
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            final reports = snapshot.data!;
            if (reports.isEmpty) {
              return const ListTile(
                title: Text('Nenhuma ocorrência sincronizada.'),
              );
            }
            return Column(
              children: [
                for (final report in reports)
                  ListTile(
                    title: Text(_types[report['tipo']] ?? 'Ocorrência'),
                    subtitle: Text(
                      '${_levels[report['trafegabilidade']] ?? 'Trafegabilidade indefinida'} · ${_dateLabel(report['registrado_em'])}',
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _dateLabel(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
  if (date == null) return 'Horário indisponível';
  String pad(int part) => part.toString().padLeft(2, '0');
  return '${pad(date.day)}/${pad(date.month)} ${pad(date.hour)}:${pad(date.minute)}';
}
