import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_frame.dart';
import '../../ui/widgets/page_intro.dart';
import '../view_models/profile_area_view_model.dart';
import '../view_models/profile_selection_view_model.dart';
import 'components/profile_card.dart';
import 'components/profile_icon.dart';
import 'profile_area_page.dart';

class ProfileSelectionPage extends StatelessWidget {
  const ProfileSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileSelectionViewModel>();
    final selected = viewModel.selected;
    return AppFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageIntro(
            eyebrow: 'Acesso de demonstração',
            title: 'Escolha seu perfil',
            description: 'Explore o AgroCarajás Connect como produtor, comprador ou motorista.',
            icon: Icons.eco_outlined,
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 14.0;
              final width = constraints.maxWidth >= 780
                  ? (constraints.maxWidth - 2 * gap) / 3
                  : constraints.maxWidth;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (profile, description) in viewModel.options)
                    SizedBox(
                      width: width,
                      child: ProfileCard(
                        label: profile.label,
                        description: description,
                        icon: profile.icon,
                        selected: selected == profile,
                        onTap: () => viewModel.select(profile),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: selected == null
                  ? null
                  : () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => Provider(
                          create: (_) => ProfileAreaViewModel(selected),
                          child: const ProfileAreaPage(),
                        ),
                      ),
                    ),
              child: const Text('Acessar área'),
            ),
          ),
        ],
      ),
    );
  }
}
