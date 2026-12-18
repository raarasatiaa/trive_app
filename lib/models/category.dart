/// Data kategori destinasi pada katalog Trive.
class Category {
  const Category({required this.id, required this.name, this.description = ''});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      description: _asString(json['description']),
    );
  }

  final int id;
  final String name;
  final String description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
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
    return int.tryParse(value.trim()) ?? 0;
  }
  return 0;
}

String _asString(Object? value) => value?.toString() ?? '';
