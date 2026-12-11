import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/app_theme.dart';
import '../../ui/widgets/app_frame.dart';
import '../../ui/widgets/page_intro.dart';
import '../view_models/profile_area_view_model.dart';
import 'components/profile_entry_card.dart';
import 'components/profile_icon.dart';

class ProfileAreaPage extends StatelessWidget {
  const ProfileAreaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileAreaViewModel>();
    return AppFrame(
      action: TextButton.icon(
        onPressed: () {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) {
            navigator.pop();
          } else {
            navigator.pushReplacementNamed('/');
          }
        },
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Trocar perfil'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageIntro(
            eyebrow: 'Demonstração · ${viewModel.profile.label}',
            title: viewModel.heading,
            description: viewModel.summary,
            icon: viewModel.profile.icon,
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final highlight in viewModel.highlights)
                Chip(
                  backgroundColor: softGreen,
                  side: BorderSide.none,
                  label: Text(highlight),
                ),
            ],
          ),
          const SizedBox(height: 22),
          for (final item in viewModel.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProfileEntryCard(
                title: item.title,
                details: item.details,
                status: item.status,
              ),
            ),
        ],
      ),
    );
  }
}
