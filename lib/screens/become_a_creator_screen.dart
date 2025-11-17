// lib/screens/become_a_creator_screen.dart
import 'dart:io'; // For File type
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/services/api_service.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:image_picker/image_picker.dart'; // For picking images
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class BecomeACreatorScreen extends StatefulWidget {
  final UserModel currentUser; // The currently logged-in user

  const BecomeACreatorScreen({super.key, required this.currentUser});

  @override
  State<BecomeACreatorScreen> createState() => _BecomeACreatorScreenState();
}

class _BecomeACreatorScreenState extends State<BecomeACreatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  late TextEditingController _creatorUsernameController;
  late TextEditingController _bioController;

  File? _avatarImageFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.currentUser.email);
    // Pre-fill username with current username, user can change it
    _creatorUsernameController = TextEditingController(text: widget.currentUser.username);
    _bioController = TextEditingController(text: widget.currentUser.bio ?? '');
  }

  Future<void> _pickAvatarImage() async {
    if (_isLoading) return;
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (image != null) {
        setState(() {
          _avatarImageFile = File(image.path);
        });
      }
    } catch (e) {
      print('Error picking avatar image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e'), backgroundColor: AppColors.priceRed),
        );
      }
    }
  }

  Future<void> _submitUpgradeRequest() async {
    if (_isLoading) return;
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        // For now, we are not uploading the _avatarImageFile.
        // We would need a backend endpoint to upload the file and get a URL.
        // So, avatarUrl will be null or a placeholder if we were to send one.
        String? placeholderAvatarUrl;
        if (_avatarImageFile != null) {
          // In a real app:
          // placeholderAvatarUrl = await _apiService.uploadAvatar(_avatarImageFile!);
          // For now, we can simulate or just not send it until file upload is implemented.
          print("Avatar image selected: ${_avatarImageFile!.path}, but not uploading yet.");
        }

        UserModel? upgradedUser = await _apiService.upgradeToCreator(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          creatorUsername: _creatorUsernameController.text.trim(),
          bio: _bioController.text.trim().isNotEmpty ? _bioController.text.trim() : null,
          avatarUrl: placeholderAvatarUrl, // Pass null or a placeholder for now
        );

        if (upgradedUser != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Congratulations, ${upgradedUser.name}! You are now a Creator.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(upgradedUser); // Return the upgraded user model
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upgrade failed: ${e.toString().replaceFirst("Exception: ", "")}'),
              backgroundColor: AppColors.priceRed,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _creatorUsernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        readOnly: readOnly || _isLoading,
        maxLines: maxLines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Become a Creator'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Verify your account and set up your Creator profile.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.secondaryText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _buildTextField(
                  controller: _emailController,
                  label: 'Your Email (Cannot be changed)',
                  readOnly: true, // Email is from logged-in user, not editable
                ),
                _buildTextField(
                  controller: _passwordController,
                  label: 'Verify Current Password',
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your current password.';
                    }
                    if (value.length < 7) {
                      return 'Password must be at least 7 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Creator Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _creatorUsernameController,
                  label: 'Creator Username',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a creator username.';
                    }
                    if (value.trim().length < 3) {
                      return 'Creator username must be at least 3 characters.';
                    }
                    if (value.contains(' ')) {
                      return 'Username cannot contain spaces.';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  controller: _bioController,
                  label: 'Bio (Optional)',
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 20),
                Text('Creator Avatar (Optional)', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(40), // Circular
                        image: _avatarImageFile != null
                            ? DecorationImage(
                          image: FileImage(_avatarImageFile!),
                          fit: BoxFit.cover,
                        )
                            : (widget.currentUser.avatarUrl != null && widget.currentUser.avatarUrl!.isNotEmpty
                            ? DecorationImage(
                          image: NetworkImage(widget.currentUser.avatarUrl!),
                          fit: BoxFit.cover,
                        )
                            : null),
                      ),
                      child: (_avatarImageFile == null && (widget.currentUser.avatarUrl == null || widget.currentUser.avatarUrl!.isEmpty))
                          ? const Icon(FontAwesomeIcons.userAstronaut, size: 30, color: AppColors.iconGrey)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(FontAwesomeIcons.image, size: 16),
                        label: Text(_avatarImageFile == null ? 'Choose Image' : 'Change Image'),
                        onPressed: _pickAvatarImage,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submitUpgradeRequest,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                      : const Text('Upgrade to Creator Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
