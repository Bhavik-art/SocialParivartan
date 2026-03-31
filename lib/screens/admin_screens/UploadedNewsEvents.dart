import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadedNewsEventsScreen extends StatelessWidget {
  const UploadedNewsEventsScreen({super.key});

  Future<void> _deleteNewsEvent(String documentId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('news_events')
          .doc(documentId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('News/Event deleted successfully!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete news/event: $error')),
      );
    }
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
          'Uploaded News/Events',
          style: TextStyle(
            fontSize: 28,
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('news_events')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('No news/events found.'));
            }
            final events = snapshot.data!.docs;
            return SingleChildScrollView(
              child: Column(
                children: events.map((event) {
                  final title = event['title'];
                  final description = event['description'];
                  final location = event['location'];
                  final date = event['date'];
                  final imageBase64 = event['imageBase64'];
                  final imageBytes = imageBase64 != null ? base64Decode(imageBase64) : null;
                  final formattedDate = date != null
                      ? DateTime.parse(date).toLocal().toString()
                      : 'No date selected';
                  final documentId = event.id;

                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    shadowColor: Colors.black.withOpacity(0.2),
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(description),
                          const SizedBox(height: 8),
                          if (location != null) Text('Location: $location'),
                          const SizedBox(height: 8),
                          Text('Date: $formattedDate'),
                          const SizedBox(height: 8),
                          if (imageBytes != null)
                            GestureDetector(
                              onTap: () {},
                              child: Image.memory(imageBytes),
                            ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () => _deleteNewsEvent(documentId, context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
