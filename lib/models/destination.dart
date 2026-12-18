/// Data destinasi wisata pada katalog Trive.
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.ticketPrice,
    this.imageUrl = '',
    this.description = '',
    required this.categoryId,
    required this.cityId,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      location: _asString(json['location']),
      ticketPrice: _asInt(json['ticket_price']),
      imageUrl: _asString(json['image_url']),
      description: _asString(json['description']),
      categoryId: _asInt(json['category_id']),
      cityId: _asInt(json['city_id']),
    );
  }

  final int id;
  final String name;
  final String location;
  final int ticketPrice;
  final String imageUrl;
  final String description;
  final int categoryId;
  final int cityId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'location': location,
      'ticket_price': ticketPrice,
      'image_url': imageUrl,
      'description': description,
      'category_id': categoryId,
      'city_id': cityId,
    };
  }
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    final String trimmed = value.trim();
    return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt() ?? 0;
  }
  return 0;
}

String _asString(Object? value) => value?.toString() ?? '';
