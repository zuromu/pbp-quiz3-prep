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

  // TODO 7: Build a Plant from one JSON object of /api/v1/plants/.
  // Open http://127.0.0.1:8000/api/v1/plants/ to see the exact key names.
  // planted_on is a "YYYY-MM-DD" string and notes can be null.
  factory Plant.fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('TODO 7');
  }
}
