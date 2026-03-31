import 'dart:convert'; // For base64 encoding
import 'dart:typed_data'; // For handling Uint8List
import 'dart:io'; // For File operations
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geocoding/geocoding.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _issueType;
  String? _title;
  String? _description;
  XFile? _image;
  Uint8List? _imageBytes;
  LatLng _currentLatLng =
      const LatLng(37.42796133580664, -122.085749655962); // Default location
  final MapController _mapController = MapController();
  bool _isUploading = false;
  bool _locationFetched = false;
  final double _zoomLevel = 14.0; // Initial zoom level

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // Pick and Compress Image
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final compressedFile = await _compressImage(pickedFile);
      setState(() {
        _image = compressedFile;
        _loadImageBytes();
      });
    }
  }

  // Compress Image (Resize and Adjust Quality)
  Future<XFile?> _compressImage(XFile image) async {
    try {
      final bytes = await image.readAsBytes();
      final imageData = img.decodeImage(Uint8List.fromList(bytes));
      if (imageData != null) {
        // Resize the image to a smaller resolution (e.g., 800x600)
        final resizedImage = img.copyResize(imageData, width: 800);
        final compressedBytes = img.encodeJpg(resizedImage, quality: 85);
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/${image.name}');
        await tempFile.writeAsBytes(compressedBytes);
        return XFile(tempFile.path);
      }
    } catch (e) {
      print('Error compressing image: $e');
    }
    return image;
  }

  // Load Image Bytes
  Future<void> _loadImageBytes() async {
    if (_image != null) {
      final bytes = await _image!.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  // Get Current Location
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    if (!serviceEnabled || permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission denied')),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentLatLng = LatLng(position.latitude, position.longitude);
      _locationFetched = true;
    });
    _mapController.move(_currentLatLng, _zoomLevel);
  }

  // Get Address from Latitude and Longitude
  Future<String?> _getAddressFromLatLng(LatLng latLng) async {
    try {
      final placemarks =
          await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return '${place.locality}, ${place.country}';
      }
    } catch (e) {
      print('Error fetching address: $e');
    }
    return 'Unknown location';
  }

  // Upload Image to Firebase Storage
  Future<String?> _uploadImageToStorage(XFile image) async {
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('issues/${DateTime.now().millisecondsSinceEpoch}');
      final uploadTask = storageRef.putFile(File(image.path));

      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Error uploading image to Firebase Storage: $e');
    }
    return null;
  }

  // Submit Issue to Firestore
  Future<void> _submitIssue() async {
    if (!_formKey.currentState!.validate()) return;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    if (!serviceEnabled || permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Location permission is required to report an issue')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please log in to report an issue')));
        return;
      }

      final address = await _getAddressFromLatLng(_currentLatLng);

      // Convert image to base64 string if image is not null
      String? base64Image;
      if (_image != null) {
        final imageBytes = await _image!.readAsBytes();
        base64Image = base64Encode(imageBytes);
      }

      // Add issue without image first
      final issueRef =
          await FirebaseFirestore.instance.collection('issues').add({
        'userId': user.uid,
        'issueType': _issueType,
        'title': _title,
        'description': _description,
        'location': address ?? 'Unknown location',
        'latitude': _currentLatLng.latitude,
        'longitude': _currentLatLng.longitude,
        'timestamp': FieldValue.serverTimestamp(),
        'img': base64Image, // Store base64 encoded image here
      });

      print('Issue document created: ${issueRef.id}');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue reported successfully')),
      );
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      print('Error submitting issue: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to report issue')),
      );
    } finally {
      setState(() {
        _isUploading = false;
        _image = null;
        _imageBytes = null;
      });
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
          'Report Issues ',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title field
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                onChanged: (value) => setState(() => _title = value),
              ),
              const SizedBox(height: 16),

              // Description field
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                onChanged: (value) => setState(() => _description = value),
              ),
              const SizedBox(height: 16),

              // Issue type dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Issue Type'),
                items: const [
                  DropdownMenuItem(
                      value: 'street_light', child: Text('Street Light')),
                  DropdownMenuItem(value: 'garbage', child: Text('Garbage')),
                  DropdownMenuItem(value: 'road', child: Text('Road')),
                  DropdownMenuItem(value: 'water', child: Text('Water')),
                ],
                onChanged: (value) => setState(() => _issueType = value),
              ),
              const SizedBox(height: 16),

              // Image picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: _imageBytes == null
                      ? const Center(child: Text('Add Photo'))
                      : Image.memory(
                          _imageBytes!,
                          fit: BoxFit.cover,
                          height: 150, // Smaller height
                          width: double.infinity, // Full width
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Map view
              SizedBox(
                height: 300,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter:
                        _locationFetched ? _currentLatLng : const LatLng(0, 0),
                    initialZoom: _zoomLevel,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _currentLatLng,
                          width: 50.0,
                          height: 50.0,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton(
                onPressed: _isUploading ? null : _submitIssue,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      const Color(0xFF6A1B9A)), // AppBar color
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit',
                        style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
