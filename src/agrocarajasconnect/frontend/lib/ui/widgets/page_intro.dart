import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class PageIntro extends StatelessWidget {
  const PageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 680;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(wide ? 38 : 24),
          decoration: BoxDecoration(
            color: darkGreen,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: text.labelLarge?.copyWith(
                        color: const Color(0xffc8dfa7),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: (wide ? text.displaySmall : text.headlineMedium)
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: text.bodyLarge?.copyWith(
                        color: const Color(0xffe1ebdf),
                      ),
                    ),
                  ],
                ),
              ),
              if (wide) ...[
                const SizedBox(width: 24),
                ExcludeSemantics(
                  child: Container(
                    width: 116,
                    height: 116,
                    decoration: const BoxDecoration(
                      color: Color(0xff335340),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 58, color: const Color(0xffd3e7ab)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
