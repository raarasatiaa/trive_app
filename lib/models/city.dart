/// Data kota pada katalog Trive.
class City {
  const City({required this.id, required this.name, this.province = ''});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      province: _asString(json['province']),
    );
  }

  final int id;
  final String name;
  final String province;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'id': id, 'name': name, 'province': province};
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
