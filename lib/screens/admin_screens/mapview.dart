import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GeoTaggingMapPage extends StatelessWidget {
  GeoTaggingMapPage({super.key});

  // Firebase Firestore collection reference
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 90,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4B0082), Color(0xFF6A2A92)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4,
        title: const Text(
          'Map View',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,color: Colors.white,),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: _firestore.collection('issues').get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading data'));
          }

          // Fetch Firestore data safely
          final complaints = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>?; // Ensure type safety
            return {
              'title': data?['title'] ?? 'No Title',
              'description': data?['issueType'] ?? 'No Description',
              'latitude': (data?['latitude'] as num?)?.toDouble() ?? 0.0,
              'longitude': (data?['longitude'] as num?)?.toDouble() ?? 0.0,
              'status': data?['status'] ?? 'Unknown',
              'location': data?['location'] ?? 'No Location',
            };
          }).toList();

          return FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(19.3861134, 72.8284522), // Default (Vasai-Virar, India)
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
              ),
              MarkerLayer(
                markers: complaints.map((complaint) {
                  return Marker(
                    point: LatLng(complaint['latitude'], complaint['longitude']),
                    width: 80,
                    height: 80,
                    child: GestureDetector(
                      onTap: () {
                        _showComplaintDetails(context, complaint);
                      },
                      child: const Icon(
                        Icons.location_on,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showComplaintDetails(BuildContext context, Map<String, dynamic> complaint) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                complaint['title'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                complaint['description'],
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Location: ${complaint['location']}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'Status: ${complaint['status']}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(complaint['status']),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Resolved':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
