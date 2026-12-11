import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.dark = false});

  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: dark ? primaryGreen : const Color(0xffedf3e8),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: dark ? Colors.white : primaryGreen),
    );
  }
}
