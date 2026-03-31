import 'package:SocialPrivartan/screens/user_screens/HomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isEmailVerified = false;
  bool _isResending = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _checkIfLoggedIn();
  }

  // Check if the user is logged in and email verified
  Future<void> _checkIfLoggedIn() async {
    final user = _auth.currentUser;
    if (user != null) {
      // Check if email is verified
      await _checkEmailVerified();
    } else {
      // Handle the case where the user is not logged in
      // You can navigate to the login screen if needed
    }
  }

  // Check email verification status periodically
  Future<void> _checkEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Reload the user's information
    await user.reload();
    setState(() {
      _isEmailVerified = user.emailVerified;
    });

    // If email is verified, navigate to the HomeScreen
    if (_isEmailVerified) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  Future<void> _resendVerificationEmail() async {
    setState(() => _isResending = true);
    try {
      final user = _auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No user is currently logged in.')),
        );
        return;
      }

      // Send verification email
      await user.sendEmailVerification();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent!')),
      );

      // Start a timer to check if the email is verified within 60 seconds
      Future.delayed(const Duration(seconds: 60), () async {
        final user = _auth.currentUser;
        if (user != null) {
          await user.reload();
          if (user.emailVerified) {
            // If email is verified, stop further checks
            return;
          } else {
            // If email is not verified, delete the account and remove data from Firestore
            try {
              print("Attempting to delete user data from Firestore.");

              // Delete user data from Firestore first and confirm it's deleted
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .delete()
                  .then((value) {
                print("User data deleted from Firestore.");
              }).catchError((e) {
                print("Error deleting user data from Firestore: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting user data: $e')),
                );
              });

              // Wait for 10 seconds before deleting the account
              await Future.delayed(const Duration(seconds: 10));
              print("10-second delay completed.");

              // Now delete the user account
              await user.delete();
              print("User account deleted.");

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Your account has been deleted.')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error deleting account or data: $e')),
              );
              print("Error deleting user data: $e");
            }
          }
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      print("Error: $e");
    } finally {
      setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Circular Logo Background
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.8),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.email,
                      size: 80,
                      color: Color(0xFF6A11CB),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Email Verification Card
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Heading for the Email Verification Screen
                          Text(
                            'Verify Your Email',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: Colors.deepPurple.shade900,
                              shadows: const [
                                Shadow(
                                  blurRadius: 4,
                                  color: Colors.black26,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          // Subheading
                          const Text(
                            'Please check your inbox for the verification email.',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          // Verify Button
                          ElevatedButton(
                            onPressed: _isEmailVerified
                                ? null
                                : _checkEmailVerified, // Disable when already verified
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: const Color(0xFF6A11CB),
                            ),
                            child: _isEmailVerified
                                ? const Text(
                                    'Email Verified!',
                                    style: TextStyle(color: Colors.white),
                                  )
                                : const Text(
                                    'Check Verification',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),

                          const SizedBox(height: 16),
                          // Resend Button
                          ElevatedButton(
                            onPressed:
                                _isResending ? null : _resendVerificationEmail,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: const Color(0xFF2575FC),
                            ),
                            child: _isResending
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    'Resend Verification Email',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
