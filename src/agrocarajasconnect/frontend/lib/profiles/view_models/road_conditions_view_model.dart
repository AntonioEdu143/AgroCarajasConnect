import '../../data/remote/api_client.dart';

class RoadConditionsViewModel {
  const RoadConditionsViewModel({
    required this.api,
    required this.eixoId,
    required this.queueReport,
  });

  final ApiClient api;
  final int? eixoId;
  final Future<void> Function(JsonObject) queueReport;

  Future<List<JsonObject>> loadReports() {
    final axis = eixoId;
    return axis == null
        ? Future.value(const [])
        : api.list('/ocorrencias?eixo_id=$axis');
  }

  Future<void> report({
    required String id,
    required String type,
    required String accessibility,
    required double latitude,
    required double longitude,
    String? photo,
  }) => queueReport({
    'idempotency_key': id,
    'eixo_id': eixoId,
    'tipo': type,
    'trafegabilidade': accessibility,
    'latitude': latitude,
    'longitude': longitude,
    'foto_url': photo,
  });
}
