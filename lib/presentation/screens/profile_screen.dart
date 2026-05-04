import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  String? _profileImageUrl;
  final ImagePicker _picker = ImagePicker();
  
  String _name = 'Loading...';
  String _email = 'Loading...';
  String _mobile = '';
  String _gender = '';
  int _age = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          setState(() {
            _name = data['name'] ?? 'User';
            _email = data['email'] ?? user.email ?? '';
            _mobile = data['mobile'] ?? '';
            _gender = data['gender'] ?? '';
            _age = data['age'] ?? 0;
            _profileImageUrl = data['profileImageUrl'];
          });
        } else {
          setState(() {
            _email = user.email ?? '';
            _name = 'User';
          });
        }
      } catch (e) {
        debugPrint('Error fetching user data: $e');
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
        await _uploadProfileImage();
      }
    } catch (e) {
      debugPrint("Error picking profile image: $e");
    }
  }

  Future<void> _uploadProfileImage() async {
    if (_profileImage == null) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('users/${user.uid}/profile_images/avatar.jpg');
      
      await ref.putFile(_profileImage!);
      final url = await ref.getDownloadURL();
      
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'profileImageUrl': url,
      });

      setState(() {
        _profileImageUrl = url;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated!')),
        );
      }
    } catch (e) {
      debugPrint("Error uploading image: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload image')),
        );
      }
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/splash', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Avatar Section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryTeal.withOpacity(0.1),
                      border: Border.all(color: AppTheme.primaryTeal, width: 2),
                      image: _profileImage != null
                          ? DecorationImage(image: FileImage(_profileImage!), fit: BoxFit.cover)
                          : _profileImageUrl != null
                              ? DecorationImage(image: NetworkImage(_profileImageUrl!), fit: BoxFit.cover)
                              : null,
                    ),
                    child: _profileImage == null && _profileImageUrl == null
                        ? const Icon(Icons.person, size: 60, color: AppTheme.primaryTeal)
                        : null,
                  ).animate().scale(duration: 400.ms),
                  
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.mintGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _name,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkTeal,
              ),
            ).animate().fadeIn(delay: 200.ms),
            Text(
              _email,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ).animate().fadeIn(delay: 300.ms),
            
            const SizedBox(height: 32),
            
            // Info Column
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  _buildVerticalInfoRow(Icons.calendar_today, 'Age', _age > 0 ? '$_age Years' : 'Not Set'),
                  const Divider(height: 24),
                  _buildVerticalInfoRow(Icons.people_outline, 'Gender', _gender.isNotEmpty ? _gender : 'Not Set'),
                  const Divider(height: 24),
                  _buildVerticalInfoRow(Icons.phone_outlined, 'Mobile', _mobile.isNotEmpty ? _mobile : 'Not Set'),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

            const SizedBox(height: 40),
            
            // Settings List
            _buildProfileOption(Icons.person_outline, 'Personal Information', delay: 400, onTap: _showPersonalInformation),
            _buildProfileOption(Icons.medical_information_outlined, 'Medical Records', delay: 500, onTap: _showMedicalRecordsInfo),
            _buildProfileOption(Icons.notifications_outlined, 'Notifications', delay: 600, onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notifications are enabled')));
            }),
            _buildProfileOption(Icons.security_outlined, 'Privacy & Security', delay: 700, onTap: _showPrivacySecurity),
            
            const SizedBox(height: 40),
            
            // Logout Button
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: AppTheme.alertCoral),
              label: Text(
                'Log Out',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.alertCoral,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                side: const BorderSide(color: AppTheme.alertCoral, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalInfoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryTeal, size: 24),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey.shade500,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppTheme.darkTeal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileOption(IconData icon, String title, {required int delay, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primaryTeal),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        onTap: onTap,
      ),
    ).animate().fadeIn(delay: delay.ms).slideX(begin: 0.1);
  }

  void _showPersonalInformation() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Personal Information', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkTeal)),
            const SizedBox(height: 20),
            _buildVerticalInfoRow(Icons.person, 'Full Name', _name),
            const SizedBox(height: 16),
            _buildVerticalInfoRow(Icons.email, 'Email Address', _email),
            const SizedBox(height: 16),
            _buildVerticalInfoRow(Icons.calendar_today, 'Age', '$_age Years'),
            const SizedBox(height: 16),
            _buildVerticalInfoRow(Icons.people, 'Gender', _gender),
            const SizedBox(height: 16),
            _buildVerticalInfoRow(Icons.phone, 'Mobile Number', _mobile),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal, foregroundColor: Colors.white),
              child: Text('Close', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  void _showMedicalRecordsInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.medical_information, size: 40, color: AppTheme.primaryTeal),
        content: Text(
          'Your detailed medical records and AI scans are securely saved in the "History" tab. Please navigate there to view your full diagnostic timeline.',
          style: GoogleFonts.poppins(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Got It', style: GoogleFonts.poppins(color: AppTheme.primaryTeal))),
        ],
      ),
    );
  }

  void _showPrivacySecurity() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Privacy & Security', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.darkTeal)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.security, size: 50, color: AppTheme.mintGreen),
            const SizedBox(height: 16),
            Text(
              'Your data is securely stored using Firebase\'s encrypted databases. Only you and your authorized medical professionals have access to your dental scans and history.',
              style: GoogleFonts.poppins(fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text('App Version 1.0.0', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close', style: GoogleFonts.poppins(color: AppTheme.primaryTeal))),
        ],
      ),
    );
  }
}
