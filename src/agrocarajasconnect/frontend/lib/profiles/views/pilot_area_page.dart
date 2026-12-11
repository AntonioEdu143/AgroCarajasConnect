import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_view_model.dart';
import '../../auth/login_page.dart';
import '../../data/local/local_database.dart';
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
import '../../ui/widgets/page_intro.dart';
import '../models/account_profile.dart';
import 'components/profile_icon.dart';
import 'harvest_authorization.dart';
import 'road_conditions.dart';

class PilotAreaPage extends StatelessWidget {
  const PilotAreaPage({super.key, this.expectedProfile});

  final AccountProfile? expectedProfile;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel?>();
    final session = auth?.session;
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

    return MultiProvider(
      key: ValueKey(session.id),
      providers: [
        ChangeNotifierProvider(
          create: (context) => SyncViewModel(
            context.read<LocalDatabase>(),
            session.id,
            auth!.api,
          ),
        ),
        if (session.profile != AccountProfile.motorista)
          ChangeNotifierProvider(create: (_) => OrdersViewModel(auth!.api)),
      ],
      child: AppFrame(
        action: TextButton(
          onPressed: () {
            auth!.logout();
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          child: const Text('Sair'),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageIntro(
              eyebrow: session.profile.label,
              title: session.name,
              description: 'Sessão do piloto',
              icon: session.profile.icon,
            ),
            if (session.isFieldProfile) const SyncBanner(),
            if (session.profile == AccountProfile.produtor) ...[
              const SizedBox(height: 20),
              ChangeNotifierProvider(
                create: (context) => OfferEditorViewModel(
                  OfferStore(context.read<LocalDatabase>(), session.id),
                ),
                child: const OfferForm(),
              ),
              Builder(
                builder: (context) => LocalOffersList(
                  store: OfferStore(context.read<LocalDatabase>(), session.id),
                ),
              ),
            ],
            if (session.profile != AccountProfile.motorista)
              ChangeNotifierProvider(
                create: (context) => OfferCatalogViewModel(
                  context.read<LocalDatabase>(),
                  session.id,
                  context.read<SyncViewModel>(),
                ),
                child: session.profile == AccountProfile.comprador
                    ? const BuyerCatalog()
                    : const OfferCatalog(),
              ),
            if (session.isFieldProfile)
              Builder(
                builder: (context) {
                  final sync = context.watch<SyncViewModel>();
                  return RoadConditions(
                    api: auth!.api,
                    eixoId: session.eixoId,
                    queueReport: sync.queueReport,
                    syncRevision: sync.completed,
                  );
                },
              ),
            if (session.profile == AccountProfile.produtor)
              OrdersList(
                extra: (order) => HarvestAuthorization(
                  api: auth!.api,
                  orderId: order['id'] as int,
                ),
              )
            else if (session.profile == AccountProfile.comprador)
              const OrdersList(),
            if (session.isFieldProfile)
              Builder(
                builder: (context) => TrafficLight(
                  api: auth!.api,
                  eixoId: session.eixoId,
                  syncRevision: context.watch<SyncViewModel>().completed,
                ),
              ),
            if (session.isFieldProfile)
              Builder(
                builder: (context) => FreightPanel(
                  api: auth!.api,
                  sync: context.read<SyncViewModel>(),
                  isDriver: session.profile == AccountProfile.motorista,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
