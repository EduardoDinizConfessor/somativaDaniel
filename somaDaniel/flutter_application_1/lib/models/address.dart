class Address {
  final String cep;
  final String street;
  final String neighborhood;
  final String city;
  final String state;
  final String number;
  final String complement;

  Address({
    required this.cep,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
    this.number = '',
    this.complement = '',
  });

  double deliveryFee(double subtotal) {
    if (subtotal >= 100.0) return 0.0;
    // exemplo fixo ou calculado por distância
    return 12.0;
  }
}
