import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/remote/api_client.dart';
import '../offers/offer_catalog.dart';
import '../offers/offer_catalog_view_model.dart';
import '../offers/offer_values.dart';
import '../sync/sync_view_model.dart';
import 'orders_view_model.dart';

class BuyerCatalog extends StatelessWidget {
  const BuyerCatalog({super.key});

  @override
  Widget build(BuildContext context) => OfferCatalog(
    onReserve: (offer) {
      final orders = context.read<OrdersViewModel>();
      final catalogue = context.read<OfferCatalogViewModel>();
      showDialog<void>(
        context: context,
        builder: (_) => _ReservationDialog(
          offer: offer,
          orders: orders,
          refreshOffers: () => unawaited(catalogue.refresh()),
        ),
      );
    },
  );
}

class _ReservationDialog extends StatefulWidget {
  const _ReservationDialog({
    required this.offer,
    required this.orders,
    required this.refreshOffers,
  });

  final JsonObject offer;
  final OrdersViewModel orders;
  final VoidCallback refreshOffers;

  @override
  State<_ReservationDialog> createState() => _ReservationDialogState();
}

class _ReservationDialogState extends State<_ReservationDialog> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  late final _date = TextEditingController(
    text: widget.offer['data_inicio']?.toString(),
  );
  final _point = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    _date.dispose();
    _point.dispose();
    super.dispose();
  }

  Future<void> _reserve() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.orders.reserve(
        offerId: widget.offer['id'] as String,
        quantity: decimalHundredths(parseHundredths(_quantity.text)!),
        deliveryDate: _date.text.trim(),
        receivingPoint: _point.text.trim(),
      );
      widget.refreshOffers();
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (error.statusCode == 409) widget.refreshOffers();
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Não foi possível reservar este lote.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text("Reservar ${widget.offer['nome_item']}"),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Saldo ${widget.offer['saldo_disponivel']} ${widget.offer['unidade_medida']}",
            ),
            TextFormField(
              controller: _quantity,
              decoration: const InputDecoration(labelText: 'Quantidade'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => (parseHundredths(value) ?? 0) > 0
                  ? null
                  : 'Informe uma quantidade positiva.',
            ),
            TextFormField(
              controller: _date,
              decoration: const InputDecoration(
                labelText: 'Entrega (AAAA-MM-DD)',
              ),
              validator: (value) => isCalendarDate(value?.trim() ?? '')
                  ? null
                  : 'Informe uma data válida.',
            ),
            TextFormField(
              controller: _point,
              decoration: const InputDecoration(
                labelText: 'Ponto de recebimento',
              ),
              validator: (value) =>
                  value?.trim().isNotEmpty == true ? null : 'Informe o ponto.',
            ),
            if (_error case final error?)
              Semantics(liveRegion: true, child: Text(error)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _saving ? null : _reserve,
        child: Text(_saving ? 'Reservando…' : 'Confirmar reserva'),
      ),
    ],
  );
}
