class Itinerary {
  final int? id;
  final int tripId;
  final String time;
  final String activityName;
  final String location;

  const Itinerary({
    this.id,
    required this.tripId,
    required this.time,
    required this.activityName,
    required this.location,
  });

  factory Itinerary.fromJson(Map<String, dynamic> json) => Itinerary(
    id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
    tripId: int.tryParse((json['trip_id'] ?? '').toString()) ?? 0,
    time: (json['time'] ?? '').toString(),
    activityName: (json['activity_name'] ?? '').toString(),
    location: (json['location'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {
    'trip_id': tripId,
    'time': time,
    'activity_name': activityName,
    'location': location,
  };
}
