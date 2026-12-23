/// Batas pengeluaran untuk suatu kategori perjalanan.
class Budget {
  const Budget({
    required this.id,
    required this.title,
    required this.limitAmount,
    required this.category,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: _asInt(json['id']),
      title: json['title']?.toString() ?? '',
      limitAmount: _asDouble(json['limit_amount']),
      category: json['category']?.toString() ?? '',
    );
  }

  final int id;
  final String title;
  final double limitAmount;
  final String category;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'limit_amount': limitAmount,
    'category': category,
  };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
