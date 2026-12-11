import 'package:flutter/foundation.dart';

import '../models/demo_profile.dart';

class ProfileSelectionViewModel extends ChangeNotifier {
  List<(DemoProfile, String)> get options => const [
    (DemoProfile.produtor, 'Acompanhe sua produção e suas ofertas.'),
    (DemoProfile.comprador, 'Consulte lotes e acompanhe seus pedidos.'),
    (DemoProfile.motorista, 'Consulte suas viagens e as cargas previstas.'),
  ];

  DemoProfile? _selected;
  DemoProfile? get selected => _selected;

  void select(DemoProfile profile) {
    if (_selected == profile) return;
    _selected = profile;
    notifyListeners();
  }
}
