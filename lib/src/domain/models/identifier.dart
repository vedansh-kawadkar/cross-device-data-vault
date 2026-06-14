class Identifier {
  const Identifier({
    required this.id,
    required this.name,
    required this.value,
    this.notes = '',
  });

  final String id;
  final String name;
  final String value;
  final String notes;
}
