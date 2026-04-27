import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_sample/entities/business_entity.dart';
import 'package:map_sample/map/business_registration_screen.dart';
import 'package:map_sample/services/storage_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final StorageService _storage = StorageService();
  List<BusinessEntity> _registeredBusinesses = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await _storage.loadBusinesses();
    setState(() {
      _registeredBusinesses = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Map Sample"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BusinessRegistrationScreen(),
                ),
              );
            },
            icon: Icon(Icons.store),
          ),
        ],
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(7.3075, 125.6835),
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: "com.example.map_sample",
          ),
          MarkerLayer(
            // We map our list of businesses to a list of Markers
            markers: _registeredBusinesses.map((biz) {
              return Marker(
                point: biz.location,
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () {
                    // Show business info on tap
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${biz.name} - Owner: ${biz.owner}"),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.purpleAccent,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
