import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local/local_database.dart';
import '../data/remote/api_client.dart';
import '../sync/sync_view_model.dart';

class FreightViewModel extends ChangeNotifier {
  FreightViewModel(this.api, this.sync, {required this.isDriver}) {
    _lastCompleted = sync.completed;
    sync.addListener(_syncChanged);
    if (!isDriver) {
      // Cache the producer's choices while connected for offline requests.
      _loadOrders().ignore();
    }
  }

  final ApiClient api;
  final SyncViewModel sync;
  final bool isDriver;
  late int _lastCompleted;
  late Future<List<JsonObject>> routes = _loadRoutes();
  bool _disposed = false;
  List<JsonObject>? _cachedRoutes;
  List<JsonObject>? _cachedOrders;

  void refresh() {
    if (_disposed) return;
    routes = _loadRoutes();
    notifyListeners();
  }

  void _syncChanged() {
    if (sync.completed != _lastCompleted) {
      _lastCompleted = sync.completed;
      refresh();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    sync.removeListener(_syncChanged);
    super.dispose();
  }

  Future<List<JsonObject>> _loadRoutes() async {
    try {
      return _cachedRoutes = await api.list('/rotas');
    } on ApiException catch (error) {
      if (error.isRetryable && _cachedRoutes != null) return _cachedRoutes!;
      rethrow;
    }
  }

  Future<List<JsonObject>> loadOrders() => _loadOrders();

  Future<List<JsonObject>> _loadOrders() async {
    try {
      return _cachedOrders = (await api.list('/pedidos'))
          .where((order) => order['status_pedido'] == 'AGUARDANDO_FRETE')
          .toList();
    } on ApiException catch (error) {
      if (error.isRetryable && _cachedOrders != null) return _cachedOrders!;
      rethrow;
    }
  }

  Future<(List<JsonObject>, List<JsonObject>)> tripOptions() async {
    final data = await Future.wait([api.list('/eixos'), api.list('/veiculos')]);
    return (data[0], data[1]);
  }

  Future<List<JsonObject>> reservations(int route) =>
      api.list('/rotas/$route/reservas');

  bool hasPending(int route) => sync.pending.any((operation) {
    if (operation.type != PendingOperationType.reserveFreight) return false;
    final data = jsonDecode(operation.payload!) as JsonObject;
    return data['route_id'] == route;
  });

  Future<void> publish({
    required int axis,
    required int vehicle,
    required DateTime departure,
    required String cost,
  }) async {
    await api.post('/rotas', {
      'eixo_id': axis,
      'veiculo_id': vehicle,
      'saida_prevista': departure.toUtc().toIso8601String(),
      'custo_total_viagem': cost,
    });
    refresh();
  }

  Future<void> reserve({
    required int route,
    required int order,
    required String volume,
  }) => sync.queueFreight(routeId: route, orderId: order, volume: volume);
}
