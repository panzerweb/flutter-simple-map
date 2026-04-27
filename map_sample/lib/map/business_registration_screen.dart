import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_sample/entities/business_entity.dart';
import 'package:map_sample/services/storage_service.dart';

class BusinessRegistrationScreen extends StatefulWidget {
  const BusinessRegistrationScreen({super.key});

  @override
  State<BusinessRegistrationScreen> createState() =>
      _BusinessRegistrationScreenState();
}

class _BusinessRegistrationScreenState
    extends State<BusinessRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final StorageService _storage = StorageService();
  final MapController _mapController = MapController();

  // Form Data
  String _businessName = '';
  String _ownerName = '';
  LatLng? _selectedLocation;

  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ownerController = TextEditingController();

  void _submitRegistration() {
    if (_formKey.currentState!.validate()) {
      if (_selectedLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please pin a location on the map")),
        );
        return;
      }

      // Simulation of data submission
      print("Registering Business: $_businessName");
      print("Owner: $_ownerName");
      print(
        "Location: ${_selectedLocation!.latitude}, ${_selectedLocation!.longitude}",
      );

      final businessEntity = BusinessEntity(
        name: _businessName,
        owner: _ownerName,
        location: LatLng(
          _selectedLocation!.latitude,
          _selectedLocation!.longitude,
        ),
      );

      _storage.saveBusiness(businessEntity);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Registration Successful"),
          content: Text(
            "$_businessName has been pinned at ${_selectedLocation!.latitude.toStringAsFixed(4)}, ${_selectedLocation!.longitude.toStringAsFixed(4)}",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Business"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // MAP SECTION
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: const LatLng(
                        7.3075,
                        125.6835,
                      ), // Centered near Panabo/Tagum area
                      initialZoom: 14.0,
                      onTap: (tapPosition, point) {
                        setState(() {
                          _selectedLocation = point;
                        });
                        // Smoothly move the map to center the selected point
                        _mapController.move(point, 15.0);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png', // Dark Mode Map
                        userAgentPackageName: "com.example.map_sample",
                        subdomains: const ['a', 'b', 'c', 'd'],
                      ),
                      if (_selectedLocation != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedLocation!,
                              width: 60,
                              height: 60,
                              child: const Icon(
                                Icons.store,
                                color: Colors.purpleAccent,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: FloatingActionButton.small(
                      backgroundColor: Colors.white24,
                      child: const Icon(Icons.my_location, color: Colors.white),
                      onPressed: () {
                        // Example of MapController use: Reset to initial view
                        _mapController.move(
                          const LatLng(7.3075, 125.6835),
                          14.0,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // FORM SECTION
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Business Details",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildTextField(
                        label: "Business Name",
                        icon: Icons.business,
                        onChanged: (val) => _businessName = val,
                      ),
                      const SizedBox(height: 15),

                      _buildTextField(
                        label: "Owner Name",
                        icon: Icons.person_outline,
                        onChanged: (val) => _ownerName = val,
                      ),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: _submitRegistration,
                          child: const Text(
                            "Confirm Registration",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required Function(String) onChanged,
  }) {
    return TextFormField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.purpleAccent),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (value) => value!.isEmpty ? "Required" : null,
      onChanged: onChanged,
    );
  }
}
