class Trip {
  final int? id;
  final String title;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;

  const Trip({
    this.id,
    required this.title,
    this.startDate,
    this.endDate,
    this.status = 'planned',
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: _toInt(json['id']),
    title: (json['title'] ?? '').toString(),
    startDate: _toDate(json['start_date']),
    endDate: _toDate(json['end_date']),
    status: (json['status'] ?? 'planned').toString(),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'start_date': startDate?.toIso8601String().split('T').first,
    'end_date': endDate?.toIso8601String().split('T').first,
    'status': status,
  };

  static int? _toInt(dynamic value) => value == null ? null : int.tryParse(value.toString());
  static DateTime? _toDate(dynamic value) => value == null || value.toString().isEmpty
      ? null : DateTime.tryParse(value.toString());
}
