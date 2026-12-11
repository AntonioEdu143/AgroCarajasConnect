import 'package:material_ui/material_ui.dart';

import '../../models/account_profile.dart';

extension AccountProfileIcon on AccountProfile {
  IconData get icon => switch (this) {
    AccountProfile.produtor => Icons.grass_outlined,
    AccountProfile.comprador => Icons.shopping_basket_outlined,
    AccountProfile.motorista => Icons.local_shipping_outlined,
  };
}
