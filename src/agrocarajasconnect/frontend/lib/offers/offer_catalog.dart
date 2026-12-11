import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/remote/api_client.dart';
import 'offer_catalog_view_model.dart';

class OfferCatalog extends StatelessWidget {
  const OfferCatalog({super.key, this.onReserve});

  final void Function(JsonObject)? onReserve;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OfferCatalogViewModel>();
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
                    'Vitrine de ofertas',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: viewModel.loading ? null : viewModel.refresh,
                  tooltip: 'Atualizar vitrine',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (viewModel.loading) const LinearProgressIndicator(),
            if (viewModel.error case final error?) Text(error),
            if (!viewModel.loading &&
                viewModel.error == null &&
                viewModel.offers.isEmpty)
              const Text('Nenhuma oferta publicada.'),
            for (final offer in viewModel.offers)
              ListTile(
                title: Text('${offer['nome_item']}'),
                subtitle: Text(
                  '${offer['saldo_disponivel']} ${offer['unidade_medida']} disponíveis · '
                  'R\$ ${offer['valor_unitario']} por unidade\n'
                  '${offer['data_inicio']} a ${offer['data_fim']} · Eixo ${offer['eixo_id'] ?? '—'}',
                ),
                trailing: onReserve == null
                    ? null
                    : TextButton(
                        onPressed: () => onReserve!(offer),
                        child: const Text('Reservar'),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
