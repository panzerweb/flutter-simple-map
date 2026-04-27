import 'package:latlong2/latlong.dart';

class BusinessEntity {
  final String name;
  final String owner;
  final LatLng location;

  BusinessEntity({
    required this.name,
    required this.owner,
    required this.location,
  });

  // Convert Object to Map for JSON
  Map<String, dynamic> toJson() => {
    'name': name,
    'owner': owner,
    'lat': location.latitude,
    'lng': location.longitude,
  };

  // Create Object from JSON
  factory BusinessEntity.fromJson(Map<String, dynamic> json) => BusinessEntity(
    name: json['name'],
    owner: json['owner'],
    location: LatLng(json['lat'], json['lng']),
  );
}
