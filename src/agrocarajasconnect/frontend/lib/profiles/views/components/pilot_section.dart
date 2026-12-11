import 'package:material_ui/material_ui.dart';

import '../../models/account_profile.dart';

enum PilotSection {
  overview('Visão geral', Icons.dashboard_outlined),
  offers('Minhas ofertas', Icons.inventory_2_outlined),
  catalog('Vitrine', Icons.storefront_outlined),
  orders('Pedidos', Icons.receipt_long_outlined),
  freight('Viagens e frete', Icons.local_shipping_outlined),
  roads('Condições das vias', Icons.alt_route);

  const PilotSection(this.label, this.icon);

  final String label;
  final IconData icon;

  static List<PilotSection> forProfile(AccountProfile profile) =>
      switch (profile) {
        AccountProfile.produtor => [
          overview,
          offers,
          catalog,
          orders,
          freight,
          roads,
        ],
        AccountProfile.comprador => [overview, catalog, orders],
        AccountProfile.motorista => [overview, freight, roads],
      };
}
