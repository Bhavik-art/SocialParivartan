import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _permissionsExpanded = false;

  // Permission Flags
  bool _isLocationEnabled = false;
  bool _isCameraEnabled = false;
  bool _isNotificationEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions(); // Load initial permission states
  }

  // Check and Load Initial Permission Status
  Future<void> _loadPermissions() async {
    _isLocationEnabled = await Permission.location.isGranted;
    _isCameraEnabled = await Permission.camera.isGranted;
    _isNotificationEnabled = await Permission.notification.isGranted;

    setState(() {});
  }

  // Request or Revoke Permissions Safely
  Future<void> _handlePermission(Permission permission, bool enable) async {
    if (enable) {
      await permission.request();
    } else {
      _showPermissionDialog();
    }
    _refreshPermissionStatus(); // Refresh status after request
  }

  // Refresh Permissions Status
  Future<void> _refreshPermissionStatus() async {
    _isLocationEnabled = await Permission.location.isGranted;
    _isCameraEnabled = await Permission.camera.isGranted;
    _isNotificationEnabled = await Permission.notification.isGranted;

    setState(() {});
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: const Text(
            "Permissions cannot be revoked programmatically. Please go to settings to disable them."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings',style:TextStyle(color: Colors.white) ,),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,color: Colors.white,),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            ListTile(
              title: const Text('Permissions'),
              subtitle: const Text('Manage app permissions'),
              trailing: Icon(
                _permissionsExpanded ? Icons.expand_less : Icons.expand_more,
                color: const Color(0xFF4B0082),
              ),
              onTap: () {
                setState(() {
                  _permissionsExpanded = !_permissionsExpanded;
                });
              },
            ),
            if (_permissionsExpanded) ...[
              SwitchListTile(
                title: const Text('Location Access'),
                subtitle: const Text('Allow the app to access your location'),
                value: _isLocationEnabled,
                onChanged: (value) async {
                  await _handlePermission(Permission.location, value);
                },
                activeColor: const Color(0xFF4B0082),
                activeTrackColor: const Color(0xFF6A2A92),
              ),
              SwitchListTile(
                title: const Text('Camera Access'),
                subtitle: const Text('Allow the app to access your camera'),
                value: _isCameraEnabled,
                onChanged: (value) async {
                  await _handlePermission(Permission.camera, value);
                },
                activeColor: const Color(0xFF4B0082),
                activeTrackColor: const Color(0xFF6A2A92),
              ),
              SwitchListTile(
                title: const Text('Notification Access'),
                subtitle: const Text('Allow the app to send notifications'),
                value: _isNotificationEnabled,
                onChanged: (value) async {
                  await _handlePermission(Permission.notification, value);
                },
                activeColor: const Color(0xFF4B0082),
                activeTrackColor: const Color(0xFF6A2A92),
              ),
            ],
            const Divider(),
            ListTile(
              title: const Text('Edit Profile'),
              subtitle: const Text('Update your profile details'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.pushNamed(context, '/edit-profile');
              },
              tileColor: Colors.white.withOpacity(0.9),
            ),
            const Divider(),
            ListTile(
              title: const Text('Log Out'),
              subtitle: const Text('Log out of your account'),
              trailing: const Icon(Icons.exit_to_app),
              onTap: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logging out...')),
                );
                try {
                  await _clearUserData();
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushReplacementNamed(context, '/login');
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error signing out: $e')),
                  );
                }
              },
              tileColor: Colors.white.withOpacity(0.9),
            ),
            const Divider(),
            ListTile(
              title: const Text('About'),
              subtitle: const Text('Learn more about the app'),
              trailing: const Icon(Icons.info),
              onTap: () {
                Navigator.pushNamed(context, '/about');
              },
              tileColor: Colors.white.withOpacity(0.9),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}
