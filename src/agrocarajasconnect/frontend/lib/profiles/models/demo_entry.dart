import 'demo_profile.dart';

class DemoEntry {
  const DemoEntry({
    required this.title,
    required this.context,
    required this.quantityKg,
    required this.status,
    this.capacityKg,
  });

  final String title;
  final String context;
  final int quantityKg;
  final String status;
  final int? capacityKg;
}

List<DemoEntry> demoEntriesFor(DemoProfile profile) => switch (profile) {
  DemoProfile.produtor => const [
    DemoEntry(
      title: 'Banana-prata',
      context: 'Eixo Cedere I',
      quantityKg: 120,
      status: 'Publicada',
    ),
    DemoEntry(
      title: 'Mandioca',
      context: 'Eixo Cedere I',
      quantityKg: 60,
      status: 'Publicada',
    ),
  ],
  DemoProfile.comprador => const [
    DemoEntry(
      title: 'Banana-prata',
      context: 'Feira do Produtor',
      quantityKg: 50,
      status: 'Aguardando frete',
    ),
    DemoEntry(
      title: 'Mandioca',
      context: 'Feira do Produtor',
      quantityKg: 40,
      status: 'Confirmado',
    ),
  ],
  DemoProfile.motorista => const [
    DemoEntry(
      title: 'Eixo Cedere I',
      context: 'Amanhã, às 7h',
      quantityKg: 50,
      capacityKg: 500,
      status: 'Programada',
    ),
    DemoEntry(
      title: 'Eixo Cedere II',
      context: 'Sexta-feira, às 8h',
      quantityKg: 40,
      capacityKg: 500,
      status: 'Programada',
    ),
  ],
};
