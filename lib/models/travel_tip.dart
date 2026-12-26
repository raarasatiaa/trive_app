/// Tips dan informasi perjalanan.
class TravelTip {
  const TravelTip({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
  });

  factory TravelTip.fromJson(Map<String, dynamic> json) {
    return TravelTip(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      category: _asString(json['category']),
      content: _asString(json['content']),
    );
  }

  final int id;
  final String title;
  final String category;
  final String content;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category,
      'content': content,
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
