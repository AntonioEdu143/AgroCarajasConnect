import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/local/local_database.dart';
import 'offer_editor_view_model.dart';
import 'offer_store.dart';

int? parseHundredths(String? value) {
  final raw = value?.trim().replaceAll(',', '.') ?? '';
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(raw)) return null;
  final parts = raw.split('.');
  return int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
}

bool isCalendarDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
  final date = DateTime.tryParse(value);
  return date != null && date.toIso8601String().startsWith(value);
}

class OfferForm extends StatefulWidget {
  const OfferForm({super.key});

  @override
  State<OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<OfferForm> {
  final _form = GlobalKey<FormState>();
  final _product = TextEditingController();
  final _category = TextEditingController();
  final _unit = TextEditingController(text: 'kg');
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  OfferPerishability _perishability = OfferPerishability.media;

  @override
  void dispose() {
    for (final controller in [
      _product,
      _category,
      _unit,
      _quantity,
      _price,
      _start,
      _end,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final saved = await context.read<OfferEditorViewModel>().save(
      OfferDraft(
        product: _product.text.trim(),
        category: _category.text.trim(),
        unit: _unit.text.trim(),
        quantityHundredths: parseHundredths(_quantity.text)!,
        priceCents: parseHundredths(_price.text)!,
        perishability: _perishability,
        startsOn: _start.text.trim(),
        endsOn: _end.text.trim(),
      ),
    );
    if (saved && mounted) {
      for (final controller in [
        _product,
        _category,
        _quantity,
        _price,
        _start,
        _end,
      ]) {
        controller.clear();
      }
    }
  }

  String? _required(String? value) =>
      value?.trim().isNotEmpty == true ? null : 'Preencha este campo.';

  String? _date(String? value) =>
      isCalendarDate(value?.trim() ?? '') ? null : 'Use o formato AAAA-MM-DD.';

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OfferEditorViewModel>();
    return Card(
      child: ExpansionTile(
        title: const Text('Cadastrar oferta'),
        childrenPadding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(_product, 'Produto', _required),
                _field(_category, 'Categoria', _required),
                _field(_unit, 'Unidade', _required),
                _field(
                  _quantity,
                  'Quantidade',
                  (value) => (parseHundredths(value) ?? 0) > 0
                      ? null
                      : 'Informe uma quantidade positiva.',
                  number: true,
                ),
                _field(
                  _price,
                  'Preço por unidade em reais',
                  (value) => parseHundredths(value) == null
                      ? 'Informe um preço válido.'
                      : null,
                  number: true,
                ),
                _field(_start, 'Disponível a partir de (AAAA-MM-DD)', _date),
                _field(_end, 'Disponível até (AAAA-MM-DD)', (value) {
                  final error = _date(value);
                  if (error != null) return error;
                  return value!.trim().compareTo(_start.text.trim()) >= 0
                      ? null
                      : 'Informe uma data igual ou posterior ao início.';
                }),
                DropdownButtonFormField<OfferPerishability>(
                  decoration: const InputDecoration(
                    labelText: 'Perecibilidade',
                  ),
                  initialValue: _perishability,
                  items: [
                    for (final value in OfferPerishability.values)
                      DropdownMenuItem(value: value, child: Text(value.name)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _perishability = value);
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: viewModel.saving ? null : _submit,
                  child: Text(viewModel.saving ? 'Salvando…' : 'Salvar oferta'),
                ),
                if (viewModel.error case final error?)
                  Semantics(liveRegion: true, child: Text(error)),
                if (viewModel.saved)
                  Semantics(
                    liveRegion: true,
                    child: const Text('Oferta salva neste dispositivo.'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      validator: validator,
    ),
  );
}
