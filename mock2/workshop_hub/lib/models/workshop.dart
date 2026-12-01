class Workshop {
  final int? id; // null for a new workshop, the server gives the id
  final String title;
  final String category;
  final double price;
  final DateTime date;
  final int capacity;
  final bool isOnline;
  final String description;
  final String host; // username of the host, read only

  Workshop({
    this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.date,
    required this.capacity,
    required this.isOnline,
    this.description = '',
    this.host = '',
  });

  // TODO A1: Build a Workshop from one JSON object of /api/v1/workshops/.
  // Open http://127.0.0.1:8000/api/v1/workshops/ and look at the types.
  // Careful: Django sends price as a STRING like "25000.00".
  factory Workshop.fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('TODO A1');
  }

  // TODO A2: The JSON body for POST. Leave out id and host (the server sets
  // them). price as a string with 2 decimals, date as "YYYY-MM-DD".
  Map<String, dynamic> toJson() {
    throw UnimplementedError('TODO A2');
  }
}
