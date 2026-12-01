class Plant {
  final int id;
  final String name;
  final String category;
  final int amount;
  final bool isIndoor;
  final DateTime plantedOn;
  final String? notes;

  Plant({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.isIndoor,
    required this.plantedOn,
    this.notes,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id'] as int,
      name: json['name'] as String,
      category: json['category'] as String,
      amount: json['amount'] as int,
      isIndoor: json['is_indoor'] as bool,
      plantedOn: DateTime.parse(json['planted_on'] as String),
      notes: json['notes'] as String?,
    );
  }
}
