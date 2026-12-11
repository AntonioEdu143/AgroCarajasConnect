import 'package:material_ui/material_ui.dart';

import '../../../ui/app_theme.dart';

class ProfileEntryCard extends StatelessWidget {
  const ProfileEntryCard({
    super.key,
    required this.title,
    required this.details,
    required this.status,
  });

  final String title;
  final String details;
  final String status;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: surfaceBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(details, style: text.bodyMedium?.copyWith(color: mutedText)),
          const SizedBox(height: 8),
          Text(status, style: text.labelLarge?.copyWith(color: primaryGreen)),
        ],
      ),
    );
  }
}
