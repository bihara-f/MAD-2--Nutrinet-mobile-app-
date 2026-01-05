import 'dart:io';
import 'package:flutter/material.dart';
import 'package:signup_app/services/firebase_camera_service.dart';
import 'package:signup_app/pages/camera_page.dart';

/// Profile Page - Displays user profile with Firebase Storage integrated photo
///
/// Demonstrates:
/// - Loading images from Firebase Storage
/// - Displaying profile data from Firebase Database
/// - Integration of camera feature with cloud storage
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseCameraService _cameraService = FirebaseCameraService();
  String? _profilePictureUrl;
  bool _isLoading = true;

  // Using demo user since Auth is bypassed
  static const String userId = 'demo_user_001';

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    setState(() => _isLoading = true);

    final filePath = await _cameraService.getProfilePicturePath(userId);

    if (mounted) {
      setState(() {
        _profilePictureUrl = filePath;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProfilePicture() async {
    // Navigate to camera page
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraPage()),
    );

    // Reload profile picture after returning
    _loadProfilePicture();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: const Color(0xFF0993A3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section with Profile Picture
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0993A3), Color(0xFF0B6D78)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Profile Picture
                  Stack(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child:
                              _isLoading
                                  ? Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                  : _profilePictureUrl != null
                                  ? Image.file(
                                    File(_profilePictureUrl!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.person,
                                          size: 70,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                  : Container(
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.person,
                                      size: 70,
                                      color: Colors.grey,
                                    ),
                                  ),
                        ),
                      ),

                      // Edit Button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4A019),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                            ),
                            onPressed: _updateProfilePicture,
                            iconSize: 24,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // User Name
                  const Text(
                    'Demo User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // User Email
                  const Text(
                    'demo@nutrinet.com',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Info Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Picture Status Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors:
                            _profilePictureUrl != null
                                ? [Colors.green[50]!, Colors.green[100]!]
                                : [Colors.orange[50]!, Colors.orange[100]!],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            _profilePictureUrl != null
                                ? Colors.green[200]!
                                : Colors.orange[200]!,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                _profilePictureUrl != null
                                    ? Colors.green
                                    : Colors.orange,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _profilePictureUrl != null
                                ? Icons.cloud_done
                                : Icons.cloud_upload,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _profilePictureUrl != null
                                    ? 'Profile Picture Saved'
                                    : 'No Profile Picture',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      _profilePictureUrl != null
                                          ? Colors.green[800]
                                          : Colors.orange[800],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _profilePictureUrl != null
                                    ? 'Your profile picture is set'
                                    : 'Tap button below to add profile picture',
                                style: TextStyle(
                                  fontSize: 13,
                                  color:
                                      _profilePictureUrl != null
                                          ? Colors.green[700]
                                          : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _updateProfilePicture,
                      icon: const Icon(Icons.camera_alt, size: 24),
                      label: Text(
                        _profilePictureUrl != null
                            ? 'Update Profile Picture'
                            : 'Take Profile Picture',
                        style: const TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF4A019),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
