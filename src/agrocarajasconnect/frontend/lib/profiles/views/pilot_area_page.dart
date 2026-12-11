import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_view_model.dart';
import '../../auth/login_page.dart';
import '../../data/local/local_database.dart';
import '../../data/remote/api_client.dart';
import '../../freight/freight_panel.dart';
import '../../offers/local_offers.dart';
import '../../offers/offer_catalog.dart';
import '../../offers/offer_catalog_view_model.dart';
import '../../offers/offer_editor_view_model.dart';
import '../../offers/offer_form.dart';
import '../../offers/offer_store.dart';
import '../../orders/buyer_catalog.dart';
import '../../orders/orders_list.dart';
import '../../orders/orders_view_model.dart';
import '../../sync/sync_banner.dart';
import '../../sync/sync_view_model.dart';
import '../../ui/widgets/app_frame.dart';
import '../models/account_profile.dart';
import 'components/pilot_section.dart';
import 'components/pilot_workspace.dart';
import 'harvest_authorization.dart';
import 'road_conditions.dart';

class PilotAreaPage extends StatelessWidget {
  const PilotAreaPage({super.key, this.expectedProfile});

  final AccountProfile? expectedProfile;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final session = auth.session;
    if (session == null) return const LoginPage();
    if (expectedProfile != null && session.profile != expectedProfile) {
      return AppFrame(
        child: FilledButton(
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(session.profile.route),
          child: const Text('Abrir minha área'),
        ),
      );
    }

    final api = auth.api;
    return MultiProvider(
      key: ValueKey(session.id),
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              SyncViewModel(context.read<LocalDatabase>(), session.id, api),
        ),
        if (session.profile != AccountProfile.motorista)
          ChangeNotifierProvider(create: (_) => OrdersViewModel(api)),
      ],
      child: PilotWorkspace(
        name: session.name,
        profile: session.profile,
        onLogout: () {
          auth.logout();
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        notice: session.isFieldProfile ? const SyncBanner() : null,
        sectionBuilder: (context, section) =>
            _section(context, session, api, section),
      ),
    );
  }

  Widget _section(
    BuildContext context,
    PilotSession session,
    ApiClient api,
    PilotSection section,
  ) => switch (section) {
    PilotSection.overview => const SizedBox.shrink(),
    PilotSection.offers => _ProducerOffers(ownerId: session.id),
    PilotSection.catalog => ChangeNotifierProvider(
      create: (context) => OfferCatalogViewModel(
        context.read<LocalDatabase>(),
        session.id,
        context.read<SyncViewModel>(),
      ),
      child: session.profile == AccountProfile.comprador
          ? const BuyerCatalog()
          : const OfferCatalog(),
    ),
    PilotSection.orders => OrdersList(
      extra: session.profile == AccountProfile.produtor
          ? (order) =>
                HarvestAuthorization(api: api, orderId: order['id'] as int)
          : null,
    ),
    PilotSection.freight => FreightPanel(
      api: api,
      sync: context.read<SyncViewModel>(),
      isDriver: session.profile == AccountProfile.motorista,
    ),
    PilotSection.roads => _RoadSection(api: api, axisId: session.eixoId),
  };
}

class _ProducerOffers extends StatefulWidget {
  const _ProducerOffers({required this.ownerId});

  final int ownerId;

  @override
  State<_ProducerOffers> createState() => _ProducerOffersState();
}

class _ProducerOffersState extends State<_ProducerOffers> {
  late final OfferStore _store = OfferStore(
    context.read<LocalDatabase>(),
    widget.ownerId,
  );

  @override
  Widget build(BuildContext context) => _SectionColumns(
    first: ChangeNotifierProvider(
      create: (_) => OfferEditorViewModel(_store),
      child: const OfferForm(),
    ),
    second: LocalOffersList(store: _store),
  );
}

class _RoadSection extends StatelessWidget {
  const _RoadSection({required this.api, required this.axisId});

  final ApiClient api;
  final int? axisId;

  @override
  Widget build(BuildContext context) {
    final sync = context.read<SyncViewModel>();
    final revision = context.select<SyncViewModel, int>(
      (sync) => sync.completed,
    );

    return _SectionColumns(
      first: TrafficLight(api: api, eixoId: axisId, syncRevision: revision),
      second: RoadConditions(
        api: api,
        eixoId: axisId,
        queueReport: sync.queueReport,
        syncRevision: revision,
      ),
    );
  }
}

class _SectionColumns extends StatelessWidget {
  const _SectionColumns({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const spacing = 16.0;
      final width = constraints.maxWidth >= 840
          ? (constraints.maxWidth - spacing) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          SizedBox(width: width, child: first),
          SizedBox(width: width, child: second),
        ],
      );
    },
  );
}
