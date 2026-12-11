import 'package:material_ui/material_ui.dart';

import '../../../ui/app_theme.dart';
import '../../models/account_profile.dart';
import 'pilot_navigation.dart';
import 'pilot_overview.dart';
import 'pilot_section.dart';

class PilotWorkspace extends StatefulWidget {
  const PilotWorkspace({
    super.key,
    required this.name,
    required this.profile,
    required this.onLogout,
    required this.sectionBuilder,
    this.notice,
  });

  final String name;
  final AccountProfile profile;
  final VoidCallback onLogout;
  final Widget Function(BuildContext, PilotSection) sectionBuilder;
  final Widget? notice;

  @override
  State<PilotWorkspace> createState() => _PilotWorkspaceState();
}

class _PilotWorkspaceState extends State<PilotWorkspace> {
  PilotSection _selected = PilotSection.overview;
  final Set<PilotSection> _visited = {PilotSection.overview};

  void _select(PilotSection section) {
    if (_selected == section) return;
    setState(() {
      _selected = section;
      _visited.add(section);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _layout(wide: constraints.maxWidth >= 1000),
  );

  Widget _layout({required bool wide}) {
    final sections = PilotSection.forProfile(widget.profile);
    final title = switch (widget.profile) {
      AccountProfile.produtor => 'Área do produtor',
      AccountProfile.comprador => 'Área do comprador',
      AccountProfile.motorista => 'Área do motorista',
    };

    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              child: Builder(
                builder: (context) => _navigation(sections, (section) {
                  Scaffold.of(context).closeDrawer();
                  _select(section);
                }),
              ),
            ),
      body: Row(
        children: [
          SizedBox(
            width: wide ? 246 : 0,
            child: wide
                ? DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: surfaceBorder)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 1),
                      child: _navigation(sections, _select),
                    ),
                  )
                : null,
          ),
          Expanded(
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WorkspaceBar(title: title, wide: wide),
                  Expanded(
                    child: IndexedStack(
                      index: sections.indexOf(_selected),
                      sizing: StackFit.expand,
                      children: [
                        for (final section in sections)
                          _visited.contains(section)
                              ? ExcludeFocus(
                                  excluding: section != _selected,
                                  child: TickerMode(
                                    enabled: section == _selected,
                                    child: _WorkspacePage(
                                      section: section,
                                      notice: widget.notice,
                                      child: section == PilotSection.overview
                                          ? PilotOverview(
                                              name: widget.name,
                                              profile: widget.profile,
                                              onSelect: _select,
                                            )
                                          : widget.sectionBuilder(
                                              context,
                                              section,
                                            ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigation(
    List<PilotSection> sections,
    ValueChanged<PilotSection> onSelect,
  ) => PilotNavigation(
    name: widget.name,
    profile: widget.profile,
    sections: sections,
    selected: _selected,
    onSelect: onSelect,
    onLogout: widget.onLogout,
  );
}

class _WorkspaceBar extends StatelessWidget {
  const _WorkspaceBar({required this.title, required this.wide});

  final String title;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: surfaceBorder)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: wide ? 34 : 12, vertical: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              if (!wide) ...[
                IconButton(
                  tooltip: 'Abrir menu',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(title, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspacePage extends StatelessWidget {
  const _WorkspacePage({
    required this.section,
    required this.child,
    this.notice,
  });

  final PilotSection section;
  final Widget child;
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth >= 800 ? 32.0 : 16.0;
        return SingleChildScrollView(
          key: PageStorageKey(section),
          primary: false,
          padding: EdgeInsets.fromLTRB(padding, padding, padding, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1260),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?notice,
                  if (section != PilotSection.overview) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        section.label,
                        style: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  child,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
