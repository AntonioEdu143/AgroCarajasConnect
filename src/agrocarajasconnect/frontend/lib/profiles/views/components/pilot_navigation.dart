import 'package:material_ui/material_ui.dart';

import '../../../ui/app_theme.dart';
import '../../../ui/widgets/icon_badge.dart';
import '../../models/account_profile.dart';
import 'pilot_section.dart';
import 'profile_icon.dart';

class PilotNavigation extends StatelessWidget {
  const PilotNavigation({
    super.key,
    required this.name,
    required this.profile,
    required this.sections,
    required this.selected,
    required this.onSelect,
    required this.onLogout,
  });

  final String name;
  final AccountProfile profile;
  final List<PilotSection> sections;
  final PilotSection selected;
  final ValueChanged<PilotSection> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 22, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.eco, dark: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'AgroCarajás Connect',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    for (final section in sections)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Semantics(
                          selected: selected == section,
                          child: ListTile(
                            key: ValueKey('menu-${section.name}'),
                            leading: Icon(section.icon, size: 21),
                            title: Text(
                              section.label,
                              style: text.labelLarge?.copyWith(
                                fontWeight: selected == section
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            selected: selected == section,
                            minTileHeight: 48,
                            selectedTileColor: softGreen,
                            selectedColor: primaryGreen,
                            iconColor: mutedText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onTap: () => onSelect(section),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(color: surfaceBorder, height: 24),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: IconBadge(icon: profile.icon),
                title: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                subtitle: Text(profile.label),
              ),
              TextButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, size: 19),
                label: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
