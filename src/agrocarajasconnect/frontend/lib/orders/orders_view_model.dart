import 'package:flutter/foundation.dart';

import '../data/remote/api_client.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this.api);

  final ApiClient api;
  late Future<List<JsonObject>> orders = api.list('/pedidos');

  void refresh() {
    orders = api.list('/pedidos');
    notifyListeners();
  }

  Future<void> reserve({
    required String offerId,
    required String quantity,
    required String deliveryDate,
    required String receivingPoint,
  }) async {
    await api.post('/pedidos', {
      'oferta_id': offerId,
      'quantidade': quantity,
      'data_entrega_alvo': deliveryDate,
      'ponto_recebimento': receivingPoint,
    });
    refresh();
  }
}
