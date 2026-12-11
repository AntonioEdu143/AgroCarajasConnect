import 'package:material_ui/material_ui.dart';

import '../data/local/local_database.dart';
import '../sync/sync_view_model.dart';
import 'offer_store.dart';

class LocalOffersList extends StatefulWidget {
  const LocalOffersList({super.key, required this.store});

  final OfferStore store;

  @override
  State<LocalOffersList> createState() => _LocalOffersListState();
}

class _LocalOffersListState extends State<LocalOffersList> {
  late final _offers = widget.store.watch();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<LocalOffer>>(
    stream: _offers,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Text('A lista local está indisponível.');
      }
      final offers = snapshot.data;
      if (offers == null) return const LinearProgressIndicator();
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Minhas ofertas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (offers.isEmpty)
                const Text('Nenhuma oferta cadastrada neste dispositivo.'),
              for (final offer in offers)
                ListTile(
                  title: Text(offer.productName),
                  subtitle: Text(
                    '${decimalHundredths(offer.estimatedQuantityHundredths)} ${offer.unit}',
                  ),
                  trailing: Text(switch (offer.syncStatus) {
                    OfferSyncStatus.pending => 'Pendente',
                    OfferSyncStatus.synced => 'Sincronizado',
                    OfferSyncStatus.failed => 'Erro',
                  }),
                ),
            ],
          ),
        ),
      );
    },
  );
}
