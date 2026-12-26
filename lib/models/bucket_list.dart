/// Rencana tempat yang ingin dikunjungi pengguna.
class BucketList {
  const BucketList({
    required this.id,
    required this.placeName,
    required this.targetDate,
    this.notes = '',
  });

  factory BucketList.fromJson(Map<String, dynamic> json) {
    return BucketList(
      id: _asInt(json['id']),
      placeName: _asString(json['place_name']),
      targetDate: _asString(json['target_date']),
      notes: _asString(json['notes']),
    );
  }

  final int id;
  final String placeName;

  /// Tanggal target dalam format `yyyy-MM-dd`.
  final String targetDate;
  final String notes;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'place_name': placeName,
      'target_date': targetDate,
      'notes': notes,
    };
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String _asString(Object? value) => value?.toString() ?? '';
