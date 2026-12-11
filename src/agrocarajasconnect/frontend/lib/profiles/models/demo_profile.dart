enum DemoProfile {
  produtor('Produtor'),
  comprador('Comprador'),
  motorista('Motorista');

  const DemoProfile(this.label);

  final String label;

  String get pilotRoute => '/$name';

  String get demoRoute => '/demonstracao/$name';
}
