import 'package:SocialPrivartan/screens/admin_screens/UploadedNewsEvents.dart';
import 'package:SocialPrivartan/screens/admin_screens/addevent.dart';
import 'package:SocialPrivartan/screens/admin_screens/mapview.dart';
import 'package:SocialPrivartan/screens/admin_screens/resolvedcomplaints.dart';
import 'package:SocialPrivartan/screens/admin_screens/totalcomplaints.dart';
import 'package:SocialPrivartan/screens/admin_screens/updateIssue.dart';
import 'package:SocialPrivartan/screens/admin_screens/usermanage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _complaintsStream;

  @override
  void initState() {
    super.initState();
    _complaintsStream = FirebaseFirestore.instance
        .collection('complaints')
        .orderBy('createdAt', descending: true)
        .withConverter<Map<String, dynamic>>(
          fromFirestore: (snap, _) => snap.data()!,
          toFirestore: (data, _) => data,
        )
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
       Navigator.of(context).pushReplacementNamed('/login');
       return false; 
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        drawer: _buildDrawer(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: _buildFeatureRows(context),
          ),
        ),
      ),
    );
  }

  /// AppBar with gradient background
  AppBar _buildAppBar() {
    return AppBar(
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
        'Admin Dashboard',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  /// Drawer for navigation
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4B0082), Color(0xFF6A2A92)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Admin Panel',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
                SizedBox(height: 8),
                Text(
                  'Manage your application',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            icon: Icons.people,
            title: 'Manage Users',
            onTap: () => _navigateTo(context, const UserManagementScreen()),
          ),
          const Divider(),
          _buildDrawerItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
    );
  }

  /// Feature cards data
  final List<Map<String, dynamic>> _features = [
    {
      'title': 'Total Complaints',
      'icon': Icons.report_problem,
      'color': Colors.red,
      'screen': const TrackIssuesScreen(),
    },
    {
      'title': 'Resolved Complaints',
      'icon': Icons.check_circle,
      'color': Colors.green,
      'screen': const ResolveIssueScreen(),
    },
    {
      'title': 'Update Complaints',
      'icon': Icons.update,
      'color': Colors.blue,
      'screen': const UpdateIssueScreen(),
    },
    {
      'title': 'Geo-Tagging Map',
      'icon': Icons.map,
      'color': Colors.purple,
      'screen': GeoTaggingMapPage(),
    },
    {
      'title': 'Add News/Event',
      'icon': Icons.event,
      'color': Colors.teal,
      'screen': const AddNewsEventScreen(),
    },
    {
      'title': 'Uploaded News/Event',
      'icon': Icons.event_available_rounded,
      'color': Colors.teal,
      'screen': const UploadedNewsEventsScreen(),
    },
  ];

  /// Builds feature rows dynamically
  List<Widget> _buildFeatureRows(BuildContext context) {
    List<Widget> rows = [];
    for (int i = 0; i < _features.length; i += 2) {
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildFeatureCard(context, _features[i]),
            if (i + 1 < _features.length) _buildFeatureCard(context, _features[i + 1]),
          ],
        ),
      );
      rows.add(const SizedBox(height: 16));
    }
    return rows;
  }

  /// Generic Feature Card Builder
  Widget _buildFeatureCard(BuildContext context, Map<String, dynamic> feature) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _navigateTo(context, feature['screen']),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Icon(feature['icon'], size: 48, color: feature['color']),
                const SizedBox(height: 8),
                Text(
                  feature['title'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Generic Drawer Item
  Widget _buildDrawerItem({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }

  /// Navigation helper
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }
}
