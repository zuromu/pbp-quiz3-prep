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

  factory Workshop.fromJson(Map<String, dynamic> json) {
    return Workshop(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      // Django sends DecimalField values as strings, like "25000.00".
      price: double.parse(json['price'] as String),
      date: DateTime.parse(json['date'] as String),
      capacity: json['capacity'] as int,
      isOnline: json['is_online'] as bool,
      description: json['description'] as String? ?? '',
      host: json['host'] as String? ?? '',
    );
  }

  /// Body for POST. id and host are set by the server, so they are left out.
  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'price': price.toStringAsFixed(2),
        'date': date.toIso8601String().substring(0, 10),
        'capacity': capacity,
        'is_online': isOnline,
        'description': description,
      };
}
