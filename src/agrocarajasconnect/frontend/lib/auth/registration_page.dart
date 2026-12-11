import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/remote/api_client.dart';
import '../profiles/models/account_profile.dart';
import '../ui/widgets/app_frame.dart';
import '../ui/widgets/page_intro.dart';
import 'auth_view_model.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _document = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _newAxis = TextEditingController();
  final _capacity = TextEditingController();
  final _plate = TextEditingController();

  AccountProfile? _profile;
  Future<List<JsonObject>>? _axes;
  int? _axisId;
  String _traction = '4x2';

  @override
  void dispose() {
    for (final controller in [
      _name,
      _document,
      _password,
      _confirmation,
      _newAxis,
      _capacity,
      _plate,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _hasFieldProfile => _profile?.isFieldProfile ?? false;
  String get _documentDigits =>
      _document.text.replaceAll(RegExp(r'[.\-/ \t]'), '');

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    final profile = _profile!;
    final auth = context.read<AuthViewModel>();
    final plate = _plate.text.trim().replaceAll('-', '').toUpperCase();
    final explicitAxis = _axisId ?? 0;
    final session = await auth.register({
      'nome': _name.text.trim(),
      'cpf_cnpj': _documentDigits,
      'senha': _password.text,
      'perfil': profile.apiValue,
      if (_hasFieldProfile)
        if (explicitAxis > 0)
          'eixo_id': explicitAxis
        else
          'novo_eixo': _newAxis.text.trim(),
      if (profile == AccountProfile.motorista)
        'veiculo': {
          'tipo_tracao': _traction,
          'capacidade_maxima': _capacity.text.trim().replaceAll(',', '.'),
          if (plate.isNotEmpty) 'placa': plate,
        },
    });
    if (session != null && mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(session.profile.route, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AppFrame(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageIntro(
                eyebrow: 'AgroCarajás Connect',
                title: 'Criar perfil',
                description: 'Escolha como você vai usar a plataforma.',
                icon: Icons.person_add_outlined,
              ),
              const SizedBox(height: 20),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo',
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          final length = value?.trim().length ?? 0;
                          return length < 2 || length > 120
                              ? 'Use de 2 a 120 caracteres.'
                              : null;
                        },
                      ),
                    ),
                    _field(
                      TextFormField(
                        controller: _document,
                        decoration: const InputDecoration(
                          labelText: 'CPF ou CNPJ',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (_) =>
                            RegExp(r'^(?:[0-9]{11}|[0-9]{14})$')
                                .hasMatch(_documentDigits)
                            ? null
                            : 'Informe 11 dígitos para CPF ou 14 para CNPJ.',
                      ),
                    ),
                    _field(
                      DropdownButtonFormField<AccountProfile>(
                        initialValue: _profile,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de perfil',
                        ),
                        items: [
                          for (final profile in AccountProfile.values)
                            DropdownMenuItem(
                              value: profile,
                              child: Text(profile.label),
                            ),
                        ],
                        onChanged: auth.busy
                            ? null
                            : (profile) {
                                setState(() {
                                  _profile = profile;
                                  if (_hasFieldProfile) {
                                    _axes ??= auth.registrationAxes();
                                  }
                                });
                              },
                        validator: (value) =>
                            value == null ? 'Selecione um perfil.' : null,
                      ),
                    ),
                    if (_hasFieldProfile) _axisFields(auth),
                    if (_profile == AccountProfile.motorista)
                      ..._vehicleFields(),
                    _field(
                      TextFormField(
                        controller: _password,
                        decoration: const InputDecoration(
                          labelText: 'Senha',
                          helperText: 'Use pelo menos 12 caracteres.',
                        ),
                        obscureText: true,
                        validator: (value) {
                          final length = value?.length ?? 0;
                          return length < 12 || length > 256
                              ? 'Use de 12 a 256 caracteres.'
                              : null;
                        },
                      ),
                    ),
                    _field(
                      TextFormField(
                        controller: _confirmation,
                        decoration: const InputDecoration(
                          labelText: 'Confirme a senha',
                        ),
                        obscureText: true,
                        validator: (value) => value != _password.text
                            ? 'As senhas devem ser iguais.'
                            : null,
                      ),
                    ),
                    if (auth.error case final error?)
                      _field(Semantics(liveRegion: true, child: Text(error))),
                    if (_hasFieldProfile)
                      FutureBuilder(
                        future: _axes,
                        builder: (context, snapshot) => _submitButton(
                          busy: auth.busy,
                          canSubmit: snapshot.hasData,
                        ),
                      )
                    else
                      _submitButton(busy: auth.busy, canSubmit: true),
                    TextButton(
                      onPressed: auth.busy
                          ? null
                          : () {
                              auth.clearError();
                              Navigator.of(context)
                                  .pushNamedAndRemoveUntil('/', (_) => false);
                            },
                      child: const Text('Já tenho conta'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _axisFields(AuthViewModel auth) => FutureBuilder(
    future: _axes,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _field(
          TextButton(
            onPressed: () => setState(() => _axes = auth.registrationAxes()),
            child: const Text('Eixos indisponíveis. Tentar novamente'),
          ),
        );
      }
      final axes = snapshot.data;
      if (axes == null) return _field(const LinearProgressIndicator());

      final selected = _axisId ?? (axes.isEmpty ? 0 : null);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(
            DropdownButtonFormField<int>(
              initialValue: selected,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Eixo rural'),
              items: [
                for (final axis in axes)
                  DropdownMenuItem(
                    value: axis['id'] as int,
                    child: Text(
                      "${axis['nome_polo']} · ${axis['municipio']}",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const DropdownMenuItem(
                  value: 0,
                  child: Text('Informar novo polo rural'),
                ),
              ],
              validator: (value) => value == null
                  ? 'Selecione um eixo ou informe um polo.'
                  : null,
              onChanged: auth.busy
                  ? null
                  : (value) => setState(() => _axisId = value),
            ),
          ),
          if (selected == 0)
            _field(
              TextFormField(
                controller: _newAxis,
                decoration: const InputDecoration(
                  labelText: 'Nome do polo rural',
                  helperText: 'Município de Parauapebas',
                ),
                validator: (value) {
                  final length = value?.trim().length ?? 0;
                  return length < 2 || length > 100
                      ? 'Use de 2 a 100 caracteres.'
                      : null;
                },
              ),
            ),
        ],
      );
    },
  );

  List<Widget> _vehicleFields() => [
    _field(
      DropdownButtonFormField<String>(
        initialValue: _traction,
        decoration: const InputDecoration(labelText: 'Tração do veículo'),
        items: [
          for (final traction in ['4x2', '4x4', 'Outro'])
            DropdownMenuItem(value: traction, child: Text(traction)),
        ],
        onChanged: (value) {
          if (value != null) setState(() => _traction = value);
        },
      ),
    ),
    _field(
      TextFormField(
        controller: _capacity,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Capacidade de carga (kg)',
        ),
        validator: (value) {
          final capacity = (value ?? '').trim().replaceAll(',', '.');
          final valid = RegExp(r'^[0-9]{1,8}(\.[0-9]{1,2})?$')
              .hasMatch(capacity);
          return valid && double.parse(capacity) > 0
              ? null
              : 'Informe uma capacidade maior que zero.';
        },
      ),
    ),
    _field(
      TextFormField(
        controller: _plate,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(labelText: 'Placa (opcional)'),
        validator: (value) {
          final plate = (value ?? '').trim().replaceAll('-', '').toUpperCase();
          return plate.isEmpty ||
                  RegExp(r'^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$').hasMatch(plate)
              ? null
              : 'Confira o formato da placa.';
        },
      ),
    ),
  ];

  Widget _submitButton({required bool busy, required bool canSubmit}) =>
      FilledButton(
        onPressed: busy || !canSubmit ? null : _register,
        child: Text(busy ? 'Criando perfil…' : 'Cadastrar perfil'),
      );

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
}
