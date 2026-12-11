import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/remote/api_client.dart';
import '../ui/widgets/content_list.dart';
import 'orders_view_model.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({super.key, this.extra});

  final Widget Function(JsonObject order)? extra;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersViewModel>();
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
                    'Meus pedidos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: orders.refresh,
                  tooltip: 'Atualizar pedidos',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            ContentList(
              future: orders.orders,
              emptyMessage: 'Nenhum pedido cadastrado.',
              onRetry: orders.refresh,
              itemBuilder: (order) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: Text(
                      "Pedido #${order['id']} · ${orderStatus(order['status_pedido'])}",
                    ),
                    subtitle: Text(
                      "${order['data_entrega_alvo']} · ${order['ponto_recebimento']}\n${_items(order)}",
                    ),
                  ),
                  if (extra != null) extra!(order),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _items(JsonObject order) => (order['itens'] as List<Object?>)
      .cast<JsonObject>()
      .map(
        (item) =>
            "${item['nome_item']} · ${item['quantidade']} ${item['unidade_medida']}",
      )
      .join('\n');
}

String orderStatus(Object? status) => switch (status) {
  'AGUARDANDO_FRETE' => 'Aguardando frete',
  'CONFIRMADO' => 'Confirmado',
  'COLHEITA_AUTORIZADA' => 'Colheita autorizada',
  'EM_TRANSITO' => 'Em trânsito',
  'ENTREGUE' => 'Entregue',
  _ => 'Status indisponível',
};
