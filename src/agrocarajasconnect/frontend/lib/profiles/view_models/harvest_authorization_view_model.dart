import '../../data/remote/api_client.dart';

class HarvestAuthorizationViewModel {
  const HarvestAuthorizationViewModel(this.api);

  final ApiClient api;

  Future<JsonObject> loadTraffic(int eixoId) async =>
      (await api.get('/eixos/$eixoId/semaforo')) as JsonObject;

  Future<JsonObject> loadAuthorization(int orderId) async =>
      (await api.get('/pedidos/$orderId/colheita')) as JsonObject;
}
