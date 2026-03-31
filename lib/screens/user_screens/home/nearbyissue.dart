import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class NearbyIssuesScreen extends StatefulWidget {
  const NearbyIssuesScreen({super.key});

  @override
  _NearbyIssuesScreenState createState() => _NearbyIssuesScreenState();
}

class _NearbyIssuesScreenState extends State<NearbyIssuesScreen> {
  Position? _currentPosition;
  final double _radiusInKm = 5.0; // 5 km radius for nearby issues

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // Method to get the current location of the user
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = position;
    });
  }

  // Method to calculate distance between two geographical coordinates (in km)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    double distanceInMeters = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    return distanceInMeters / 1000; // Convert to kilometers
  }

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
          'Nearby Issues',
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
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('issues').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong.'));
                }

                final issues = snapshot.data?.docs ?? [];
                if (issues.isEmpty) {
                  return const Center(child: Text('No issues found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: issues.length,
                  itemBuilder: (context, index) {
                    final issue = issues[index].data() as Map<String, dynamic>;
                    final issueType = issue['issueType'] ?? 'Unknown';
                    final location = issue['location'] ?? 'Unknown Location';
                    final description = issue['description'] ?? 'No description provided';
                    final timestamp = (issue['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                    final progress = issue['progress'] ?? 0.0;
                    final imageBase64 = issue['img'] ?? ''; // Base64 image data from Firestore
                    final issueLatitude = issue['latitude'] ?? 0.0;
                    final issueLongitude = issue['longitude'] ?? 0.0;

                    // Check if the issue is within the 5 km radius
                    double distance = _calculateDistance(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                        issueLatitude,
                        issueLongitude,
                    );

                    if (distance > _radiusInKm) {
                      return const SizedBox.shrink(); // Skip issues outside the 5 km radius
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor,
                              child: const Icon(Icons.track_changes, color: Colors.white),
                            ),
                            title: Text(
                              'Complaint #${1000 + index}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(issueType, style: Theme.of(context).textTheme.bodyMedium),
                                Text(
                                  location,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: _buildProgressIndicator(progress),
                          ),
                          if (imageBase64.isNotEmpty)
                            Image.memory(
                              base64Decode(imageBase64),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(child: Icon(Icons.error));
                              },
                            ),
                          LinearProgressIndicator(value: progress),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Description:'),
                                Text(
                                  description,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                const Text('Latest Update:'),
                                const SizedBox(height: 8),
                                Text(
                                  'Work in progress - ${(progress * 100).toStringAsFixed(0)}% complete',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Started: ${timestamp.toString().substring(0, 10)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    Text(
                                      'ETA: ${timestamp.add(const Duration(days: 7)).toString().substring(0, 10)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildProgressIndicator(double progress) {
    String status;
    Color statusColor;

    if (progress == 0.0) {
      status = 'Pending';
      statusColor = Colors.orange;
    } else if (progress == 1.0) {
      status = 'Completed';
      statusColor = Colors.green;
    } else {
      status = 'In Progress';
      statusColor = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
