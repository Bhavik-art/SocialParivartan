import 'dart:convert'; // For base64Decode
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrackProgressScreen extends StatefulWidget {
  const TrackProgressScreen({super.key});

  @override
  _TrackProgressScreenState createState() => _TrackProgressScreenState();
}

class _TrackProgressScreenState extends State<TrackProgressScreen> {
  late Stream<QuerySnapshot> _issuesStream;

  @override
  void initState() {
    super.initState();
    _issuesStream = FirebaseFirestore.instance.collection('issues').snapshots();
  }

  void _showFullScreenImage(String base64Image) {
    final decodedImage = base64Decode(base64Image);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16), // Add border radius here
          child: InteractiveViewer(
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 3,
            child: ClipRRect(
            borderRadius: BorderRadius.circular(16), // Inner border radius to persist zoom
            child: Image.memory(decodedImage, fit: BoxFit.contain),
            )
          ),
        ),
      ),
    );
  }


  Widget _buildProgressIndicator(double progress) {
    return SizedBox(
      width: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          Text(
            '${(progress).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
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
          'Track Progress',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _issuesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No issues found.'));
          }

          final issues = snapshot.data!.docs;

          return ListView.builder(
            itemCount: issues.length,
            itemBuilder: (context, index) {
              var issue = issues[index].data() as Map<String, dynamic>;
              String documentId = issues[index].id;
              final imageBase64 = issue['img'] ?? '';
              final updatedImageBase64 = issue['updatedImage'] ?? '';
              final resolvedImageBase64 = issue['resolvedImage'] ?? '';

              final images = [
                imageBase64,
                updatedImageBase64,
                resolvedImageBase64,
              ].where((image) => image.isNotEmpty).toList();
              double progress = issue['progress'] ?? 0;
              String issueType = issue['issueType'] ?? 'Unknown';
              String description =
                  issue['description'] ?? 'No description provided';
              String location = issue['location'] ?? 'Location not provided';
              final timestamp = (issue['timestamp'] as Timestamp?)?.toDate() ??
                  DateTime.now();

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        child: const Icon(Icons.track_changes,
                            color: Colors.white),
                      ),
                      title: Text(
                        'Complaint #${1000 + index}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(issueType,
                              style: Theme.of(context).textTheme.bodyMedium),
                          Text(
                            location,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: _buildProgressIndicator(progress),
                    ),
                    if (images.isNotEmpty)
                      CarouselSlider(
                        options: CarouselOptions(
                          autoPlay: false,
                          enlargeCenterPage: true,
                          aspectRatio: 16 / 9,
                          viewportFraction: 0.9,
                          enableInfiniteScroll: false,
                        ),
                        items: images.map((image) {
                          try {
                            final decodedImage = base64Decode(image);
                            return GestureDetector(
                              onTap: () => _showFullScreenImage(image),
                              child: Image.memory(
                                decodedImage,
                                fit: BoxFit.cover,
                                height: 250,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(child: Icon(Icons.error));
                                },
                              ),
                            );
                          } catch (e) {
                            return const Center(
                                child: Text('Error loading image'));
                          }
                        }).toList(),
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
                            'Work in progress - ${(progress).toStringAsFixed(0)}% complete',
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
}
