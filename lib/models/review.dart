/// Review pengguna untuk sebuah destinasi wisata.
class Review {
  const Review({
    required this.id,
    required this.destinationName,
    required this.rating,
    this.comment = '',
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: _asInt(json['id']),
      destinationName: _asString(json['destination_name']),
      rating: _asInt(json['rating']),
      comment: _asString(json['comment']),
    );
  }

  final int id;
  final String destinationName;
  final int rating;
  final String comment;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'destination_name': destinationName,
      'rating': rating,
      'comment': comment,
    };
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final String trimmed = value.trim();
    return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt() ?? 0;
  }
  return 0;
}

String _asString(Object? value) => value?.toString() ?? '';
