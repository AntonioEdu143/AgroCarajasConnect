import '../models/demo_entry.dart';
import '../models/demo_profile.dart';

typedef ProfileAreaItem = ({String title, String details, String status});

class ProfileAreaViewModel {
  ProfileAreaViewModel(this.profile) : _entries = demoEntriesFor(profile);

  final DemoProfile profile;
  final List<DemoEntry> _entries;

  String get heading => switch (profile) {
    DemoProfile.produtor => 'Minhas ofertas',
    DemoProfile.comprador => 'Meus pedidos',
    DemoProfile.motorista => 'Minhas viagens',
  };

  String get summary => switch (profile) {
    DemoProfile.produtor => 'Veja os lotes do seu perfil de demonstração.',
    DemoProfile.comprador => 'Veja as reservas do seu perfil de demonstração.',
    DemoProfile.motorista =>
      'Veja as saídas programadas no seu perfil de demonstração.',
  };

  List<String> get highlights {
    final count = _entries.length;
    final totalKg = _entries.fold(
      0,
      (total, entry) => total + entry.quantityKg,
    );
    return switch (profile) {
      DemoProfile.produtor => [
        count == 1 ? '1 oferta publicada' : '$count ofertas publicadas',
        '$totalKg kg disponíveis',
      ],
      DemoProfile.comprador => [
        count == 1 ? '1 pedido' : '$count pedidos',
        '$totalKg kg reservados',
      ],
      DemoProfile.motorista => [
        count == 1 ? '1 saída programada' : '$count saídas programadas',
        '$totalKg kg de carga prevista',
      ],
    };
  }

  Iterable<ProfileAreaItem> get items => _entries.map(
    (entry) => (
      title: entry.title,
      details: '${entry.context} · ${_quantityLabel(entry)}',
      status: entry.status,
    ),
  );

  String _quantityLabel(DemoEntry entry) {
    final capacity = entry.capacityKg;
    if (capacity != null) return '${entry.quantityKg} de $capacity kg';

    final quantity = '${entry.quantityKg} kg';
    return profile == DemoProfile.produtor ? '$quantity disponíveis' : quantity;
  }
}
