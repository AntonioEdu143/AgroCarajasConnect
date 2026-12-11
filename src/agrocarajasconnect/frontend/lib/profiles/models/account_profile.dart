enum AccountProfile {
  produtor('Produtor', 'PRODUTOR_RURAL'),
  comprador('Comprador', 'COMPRADOR_URBANO'),
  motorista('Motorista', 'MOTORISTA_FRETEIRO');

  const AccountProfile(this.label, this.apiValue);

  final String label;
  final String apiValue;

  String get route => '/$name';
  bool get isFieldProfile => this != comprador;

  static AccountProfile fromApi(Object? value) => values.firstWhere(
    (profile) => profile.apiValue == value,
    orElse: () => throw const FormatException('Perfil inválido.'),
  );
}
