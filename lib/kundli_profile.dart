import 'kundli_engine.dart';

// A saved person: birth details only (the chart itself is calculated when opened).
class KundliProfile {
  final String id;
  String name;
  String gender; // M, F or O
  int year, month, day, hour, minute;
  double tzHours;
  double lat, lon;
  String place;
  int createdAt;

  KundliProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.tzHours,
    required this.lat,
    required this.lon,
    required this.place,
    required this.createdAt,
  });

  BirthData toBirth() => BirthData(
        name: name,
        gender: gender,
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        tzHours: tzHours,
        lat: lat,
        lon: lon,
        place: place,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gender': gender,
        'year': year,
        'month': month,
        'day': day,
        'hour': hour,
        'minute': minute,
        'tz': tzHours,
        'lat': lat,
        'lon': lon,
        'place': place,
        'createdAt': createdAt,
      };

  factory KundliProfile.fromJson(Map<String, dynamic> j) {
    return KundliProfile(
      id: (j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      gender: (j['gender'] ?? 'O').toString(),
      year: (j['year'] as num?)?.toInt() ?? 2000,
      month: (j['month'] as num?)?.toInt() ?? 1,
      day: (j['day'] as num?)?.toInt() ?? 1,
      hour: (j['hour'] as num?)?.toInt() ?? 12,
      minute: (j['minute'] as num?)?.toInt() ?? 0,
      tzHours: (j['tz'] as num?)?.toDouble() ?? 5.5,
      lat: (j['lat'] as num?)?.toDouble() ?? 28.6139,
      lon: (j['lon'] as num?)?.toDouble() ?? 77.2090,
      place: (j['place'] ?? '').toString(),
      createdAt: (j['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}
