class Accommodation {
  final int? id;
  final String name;
  final String address;
  final num pricePerNight;
  final String notes;

  const Accommodation({
    this.id,
    required this.name,
    required this.address,
    required this.pricePerNight,
    this.notes = '',
  });

  factory Accommodation.fromJson(Map<String, dynamic> json) => Accommodation(
    id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
    name: (json['name'] ?? '').toString(),
    address: (json['address'] ?? '').toString(),
    pricePerNight: num.tryParse((json['price_per_night'] ?? 0).toString()) ?? 0,
    notes: (json['notes'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'price_per_night': pricePerNight,
    'notes': notes,
  };
}
