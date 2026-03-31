import 'dart:convert';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class UpdateIssueScreen extends StatefulWidget {
  const UpdateIssueScreen({super.key});

  @override
  State<UpdateIssueScreen> createState() => _UpdateIssueScreenState();
}

class _UpdateIssueScreenState extends State<UpdateIssueScreen> {
  final ImagePicker _picker = ImagePicker();
  
  final Map<String, File?> _selectedImages = {};

  final Map<String, TextEditingController> _descriptionControllers = {};
  Map<String, double> localProgress = {};



  Future<void> _pickImage(String issueId) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);

      // Read the image as bytes
      Uint8List imageBytes = await imageFile.readAsBytes();

      // Decode the image
      img.Image? image = img.decodeImage(imageBytes);

      if (image != null) {
        // Resize the image to a smaller size (e.g., 200x200 pixels)
        img.Image resizedImage = img.copyResize(image, width: 200, height: 200);

        // Convert back to Uint8List
        Uint8List resizedBytes = Uint8List.fromList(img.encodeJpg(resizedImage, quality: 85));

        // Save the resized image to a temporary file
        File resizedFile = File(imageFile.path)..writeAsBytesSync(resizedBytes);

        setState(() {
          _selectedImages[issueId] = resizedFile;
        });
      }
    }
  }


  Future<void> _updateIssue(String issueId, double progress) async {
    if (_descriptionControllers[issueId] == null ||
        _descriptionControllers[issueId]!.text.isEmpty ||
        _selectedImages[issueId] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a description and image to update progress')),
      );
      return;
    }

    try {
      String? imageBase64;
      if (_selectedImages[issueId] != null) {
        File imageFile = _selectedImages[issueId]!;

        // Read image bytes
        Uint8List imageBytes = await imageFile.readAsBytes();

        // Decode the image
        img.Image? image = img.decodeImage(imageBytes);

        if (image != null) {
          // Resize image to 200x200 pixels
          img.Image resizedImage = img.copyResize(image, width: 200, height: 200);

          // Convert resized image back to Uint8List
          Uint8List resizedBytes = Uint8List.fromList(img.encodeJpg(resizedImage, quality: 85));

          // Encode to Base64 for Firestore storage
          imageBase64 = base64Encode(resizedBytes);
        }
      }

      await FirebaseFirestore.instance.collection('issues').doc(issueId).update({
        'progress': progress,
        'updatedDescription': _descriptionControllers[issueId]!.text,
        'updatedImage': imageBase64,
      });

      setState(() {
        localProgress[issueId] = progress;
        _selectedImages.remove(issueId);
        _descriptionControllers[issueId]!.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue updated successfully')),
      );
    } catch (e) {
      print('Error updating issue: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update issue')),
      );
    }
  }



  Future<void> _resolveIssue(String issueId) async {
    if (_descriptionControllers[issueId]!.text.isEmpty || _selectedImages[issueId] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a description and image before resolving')),
      );
      return;
    }

    try {
      String? imageBase64;
      if (_selectedImages[issueId] != null) {
        final bytes = await _selectedImages[issueId]!.readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      await FirebaseFirestore.instance.collection('issues').doc(issueId).update({
        'status': 'Resolved',
        'resolvedDescription': _descriptionControllers[issueId]!.text,
        'resolvedImage': imageBase64,
      });

      setState(() {
        localProgress.remove(issueId); // Remove from progress tracking
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue resolved successfully')),
      );
    } catch (e) {
      print('Error resolving issue: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to resolve issue')),
      );
    }
  }

  Widget _buildImageWidget(String? base64String) {
    if (base64String == null || base64String.isEmpty) {
      return const SizedBox.shrink();
    }

    try {
      Uint8List imageBytes;
      if (base64String.startsWith("data:image")) {
        imageBytes = base64Decode(base64String.split(",")[1]);
      } else {
        imageBytes = base64Decode(base64String);
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.memory(
          imageBytes,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } catch (e) {
      print("Error decoding image: $e");
      return const SizedBox.shrink();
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
          'Update Issues',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('issues')
            .where('status', isEqualTo: 'Accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No accepted issues to update'));
          }

          var filteredDocs = snapshot.data!.docs
              .where((doc) => doc['status'] != 'Resolved') // Filter out resolved issues
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              var data = filteredDocs[index].data() as Map<String, dynamic>;
              String issueId = filteredDocs[index].id;
              double currentProgress = localProgress[issueId] ?? (data['progress'] ?? 0).toDouble();

              if (!_descriptionControllers.containsKey(issueId)) {
                _descriptionControllers[issueId] = TextEditingController();
              }

              bool isFullyCompleted = currentProgress == 100;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? 'No Title',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(data['description'] ?? 'No Description'),
                      const SizedBox(height: 8),

                      _buildImageWidget(data['img']),

                      const SizedBox(height: 8),

                      Text('Progress: ${currentProgress.toInt()}%'),
                      Slider(
                        value: currentProgress,
                        activeColor: const Color(0xFF6A1B9A),
                        inactiveColor: Colors.white,
                        min: 0,
                        max: 100,
                        divisions: 4,
                        label: '${currentProgress.toInt()}%',
                          onChanged: (value) {
                            if (value >= currentProgress) { // Prevent backward movement
                              setState(() {
                              localProgress[issueId] = value;
                          });
                          }
                        },
                      ),

                      TextField(
                        controller: _descriptionControllers[issueId],
                        decoration: const InputDecoration(
                          labelText: 'Update Description',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),

                      const SizedBox(height: 8),

                      ElevatedButton(
                        onPressed: ()=> _pickImage(issueId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6A1B9A),
                        ),
                        child: const Text('Pick Update Image', style: TextStyle(color: Colors.white)),
                      ),

                      if (!isFullyCompleted)
                        ElevatedButton(
                          onPressed: () => _updateIssue(issueId, currentProgress),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6A1B9A),
                          ),
                          child: const Text('Update Issue', style: TextStyle(color: Colors.white)),
                        ),

                      if (isFullyCompleted)
                        ElevatedButton(
                          onPressed: () => _resolveIssue(issueId),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A1B9A)),
                          child: const Text('Resolve Issue', style: TextStyle(color: Colors.white)),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
