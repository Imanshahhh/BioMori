class Sighting {
  final int? id;
  final int? userId;
  final String speciesName;
  final String? scientificName;
  final String type; // 'animal' or 'plant'
  final String photoPath;
  final double? latitude;
  final double? longitude;
  final String? place;
  final String notes;
  final DateTime date;

  Sighting({
    this.id,
    this.userId,
    required this.speciesName,
    this.scientificName,
    required this.type,
    required this.photoPath,
    this.latitude,
    this.longitude,
    this.place,
    this.notes = '',
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'speciesName': speciesName,
        'scientificName': scientificName,
        'type': type,
        'photoPath': photoPath,
        'latitude': latitude,
        'longitude': longitude,
        'place': place,
        'notes': notes,
        'date': date.toIso8601String(),
      };

  factory Sighting.fromMap(Map<String, dynamic> m) => Sighting(
        id: m['id'] as int?,
        userId: m['userId'] as int?,
        speciesName: m['speciesName'] as String,
        scientificName: m['scientificName'] as String?,
        type: m['type'] as String,
        photoPath: m['photoPath'] as String,
        latitude: m['latitude'] as double?,
        longitude: m['longitude'] as double?,
        place: m['place'] as String?,
        notes: (m['notes'] as String?) ?? '',
        date: DateTime.parse(m['date'] as String),
      );
}