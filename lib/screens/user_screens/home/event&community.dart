import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Community',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4B0082), Color(0xFF6A2A92)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          bottom: const TabBar(
            tabs: [Tab(text: 'Events'), Tab(text: 'Discussions')],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context); // Navigate back to the previous screen
            },
          ),
        ),
        body: const TabBarView(
          children: [EventsTab(), DiscussionsTab()],
        ),
      ),
    );
  }
}

class EventsTab extends StatefulWidget {
  const EventsTab({super.key});

  @override
  _EventsTabState createState() => _EventsTabState();
}

class _EventsTabState extends State<EventsTab> {
  final Map<String, bool> _likedEvents = {};
  final Map<String, bool> _joinedEvents = {};

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('news_events')
          .where('type', isEqualTo: 'Event')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        var events = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (context, index) {
            var event = events[index].data();
            String eventId = events[index].id;
            String? base64Image = event['imageBase64'];
            String eventDate = event['date'] ?? "";
            String formattedDate = eventDate.split("T")[0];

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => Dialog(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Image.memory(base64Decode(base64Image!),
                                fit: BoxFit.contain),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Image.memory(
                        base64Decode(base64Image!),
                        width: double.infinity,
                        height: 200, // Fixed height for consistency
                        fit: BoxFit.cover, // Keeps aspect ratio
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['title'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4B0082),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          event['description'] ?? 'No description provided',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(formattedDate,
                                style: TextStyle(color: Colors.grey.shade600)),
                            const SizedBox(width: 16),
                            Icon(Icons.location_on,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              event['location'] ?? 'No location provided',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: Icon(
                                _likedEvents[eventId] == true
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: _likedEvents[eventId] == true
                                    ? Colors.red
                                    : Colors.grey.shade600,
                              ),
                              onPressed: () {
                                setState(() {
                                  _likedEvents[eventId] =
                                      !(_likedEvents[eventId] ?? false);
                                });
                              },
                            ),
                            ElevatedButton(
                              onPressed: () {
                                _showJoinLeaveDialog(context, eventId,
                                    event['title'], _joinedEvents[eventId]);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _joinedEvents[eventId] == true
                                    ? Colors.red
                                    : const Color(0xFF4B0082),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 24),
                              ),
                              child: Text(
                                _joinedEvents[eventId] == true
                                    ? 'Leave Event'
                                    : 'Join Event',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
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
    );
  }

  void _showJoinLeaveDialog(
      BuildContext context, String eventId, String eventTitle, bool? joined) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white, // White Background
          title: Text(
            joined == true ? 'Leave Event' : 'Join Event',
            style: const TextStyle(color: Colors.black),
          ),
          content: Text(
            joined == true
                ? 'Are you sure you want to leave "$eventTitle"?'
                : 'Are you sure you want to join "$eventTitle"?',
            style: const TextStyle(color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _joinedEvents[eventId] = !(joined ?? false);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      joined == true
                          ? 'You have left "$eventTitle".'
                          : 'You have joined "$eventTitle"!',
                    ),
                    backgroundColor: joined == true ? Colors.red : Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: joined == true ? Colors.red : Colors.green,
              ),
              child: Text(
                joined == true ? 'Leave' : 'Join',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}

class DiscussionsTab extends StatelessWidget {
  const DiscussionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Discussions will be implemented soon!',
        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
      ),
    );
  }
}
