import 'package:material_ui/material_ui.dart';

import '../../models/demo_profile.dart';

extension DemoProfileIcon on DemoProfile {
  IconData get icon => switch (this) {
    DemoProfile.produtor => Icons.grass_outlined,
    DemoProfile.comprador => Icons.shopping_basket_outlined,
    DemoProfile.motorista => Icons.local_shipping_outlined,
  };
}
