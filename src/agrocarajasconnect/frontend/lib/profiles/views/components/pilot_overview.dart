import 'package:material_ui/material_ui.dart';

import '../../../ui/app_theme.dart';
import '../../../ui/widgets/icon_badge.dart';
import '../../../ui/widgets/page_intro.dart';
import '../../models/account_profile.dart';
import 'pilot_section.dart';
import 'profile_icon.dart';

class PilotOverview extends StatelessWidget {
  const PilotOverview({
    super.key,
    required this.name,
    required this.profile,
    required this.onSelect,
  });

  final String name;
  final AccountProfile profile;
  final ValueChanged<PilotSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final (description, shortcuts) = switch (profile) {
      AccountProfile.produtor => (
        'Publique sua produção e acompanhe pedidos, fretes e autorizações de colheita.',
        [
          (
            PilotSection.offers,
            'Gerenciar minhas ofertas',
            'Cadastre um lote ou consulte as ofertas salvas.',
          ),
          (
            PilotSection.orders,
            'Acompanhar pedidos',
            'Confira o andamento das compras e da colheita.',
          ),
          (
            PilotSection.freight,
            'Consultar viagens',
            'Encontre uma saída e solicite uma vaga de frete.',
          ),
        ],
      ),
      AccountProfile.comprador => (
        'Encontre produtos de origem rural e acompanhe suas compras.',
        [
          (
            PilotSection.catalog,
            'Explorar a vitrine',
            'Consulte ofertas disponíveis e reserve um lote.',
          ),
          (
            PilotSection.orders,
            'Acompanhar pedidos',
            'Confira suas reservas e os dados de entrega.',
          ),
        ],
      ),
      AccountProfile.motorista => (
        'Organize suas saídas, acompanhe as reservas e consulte as condições das vias.',
        [
          (
            PilotSection.freight,
            'Gerenciar viagens',
            'Publique saídas e consulte a ocupação e o rateio.',
          ),
          (
            PilotSection.roads,
            'Consultar as vias',
            'Confira a trafegabilidade ou registre uma ocorrência.',
          ),
        ],
      ),
    };
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageIntro(
          eyebrow: PilotSection.overview.label,
          title: firstName.isEmpty ? 'Bem-vindo' : 'Olá, $firstName',
          description: description,
          icon: profile.icon,
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final columns = constraints.maxWidth >= shortcuts.length * 245
                ? shortcuts.length
                : 1;
            final width =
                (constraints.maxWidth - (columns - 1) * spacing) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final (section, title, details) in shortcuts)
                  SizedBox(
                    width: width,
                    child: _Shortcut(
                      section: section,
                      title: title,
                      details: details,
                      onTap: () => onSelect(section),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.section,
    required this.title,
    required this.details,
    required this.onTap,
  });

  final PilotSection section;
  final String title;
  final String details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: surfaceBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconBadge(icon: section.icon),
                  const Icon(
                    Icons.arrow_forward,
                    size: 19,
                    color: primaryGreen,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(details, style: text.bodyMedium?.copyWith(color: mutedText)),
            ],
          ),
        ),
      ),
    );
  }
}
