import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ui/widgets/app_frame.dart';
import '../ui/widgets/page_intro.dart';
import 'auth_view_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final session = await context.read<AuthViewModel>().login(
      _identifier.text.replaceAll(RegExp(r'\D'), ''),
      _password.text,
    );
    if (session != null && mounted) {
      Navigator.of(context).pushReplacementNamed(session.profile.route);
    }
  }

  String? _required(String? value) =>
      value == null || value.isEmpty ? 'Preencha este campo.' : null;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AppFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageIntro(
            eyebrow: 'Acesso ao piloto',
            title: 'Entrar',
            description:
                'Entre com sua conta ou cadastre um perfil para começar.',
            icon: Icons.login,
          ),
          const SizedBox(height: 24),
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _identifier,
                    decoration: const InputDecoration(labelText: 'CPF ou CNPJ'),
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.username],
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Senha'),
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    validator: _required,
                    onFieldSubmitted: (_) {
                      if (!auth.busy) _submit();
                    },
                  ),
                  if (auth.error case final error?) ...[
                    const SizedBox(height: 12),
                    Semantics(liveRegion: true, child: Text(error)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: auth.busy ? null : _submit,
                    child: Text(auth.busy ? 'Entrando…' : 'Entrar'),
                  ),
                  TextButton(
                    onPressed: auth.busy
                        ? null
                        : () {
                            auth.clearError();
                            Navigator.of(context).pushNamed('/cadastro');
                          },
                    child: const Text('Criar perfil'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
