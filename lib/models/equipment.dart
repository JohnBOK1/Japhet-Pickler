class Equipment {
  final int id;
  final String name;
  final String type;
  final String? brand;
  final double rentalRate;
  final int quantity;
  final int availableQuantity;
  final String condition;
  final String status;

  Equipment({
    required this.id,
    required this.name,
    required this.type,
    this.brand,
    required this.rentalRate,
    required this.quantity,
    required this.availableQuantity,
    required this.condition,
    required this.status,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      brand: json['brand'],
      rentalRate: json['rental_rate'].toDouble(),
      quantity: json['quantity'],
      availableQuantity: json['available_quantity'],
      condition: json['condition'],
      status: json['status'],
    );
  }

  bool get isAvailable => status == 'available' && availableQuantity > 0;
}