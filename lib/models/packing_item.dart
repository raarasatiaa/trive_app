/// Item persiapan perjalanan pada packing list.
class PackingItem {
  const PackingItem({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.isPacked,
  });

  factory PackingItem.fromJson(Map<String, dynamic> json) {
    return PackingItem(
      id: _asInt(json['id']),
      itemName: json['item_name']?.toString() ?? '',
      quantity: _asInt(json['quantity']),
      isPacked: json['is_packed'] == true || json['is_packed'] == 1,
    );
  }

  final int id;
  final String itemName;
  final int quantity;
  final bool isPacked;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'item_name': itemName,
    'quantity': quantity,
    'is_packed': isPacked,
  };
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
