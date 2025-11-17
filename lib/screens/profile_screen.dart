// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/utils/app_text_styles.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:digisphere_app/screens/placeholder_screen.dart';
import 'package:digisphere_app/screens/my_uploads_screen.dart'; // <-- ADD THIS IMPORT
import 'package:digisphere_app/screens/upload_asset_screen.dart'; // For "Upload Your First Asset" if MyUploads is empty

class ProfileScreen extends StatelessWidget {
  final UserModel? currentUser;
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onLogout;
  final VoidCallback onNavigateToCreatorAuth; // For "Become a Creator" or Creator Login/Signup

  const ProfileScreen({
    super.key,
    this.currentUser,
    required this.onLogin,
    required this.onRegister,
    required this.onLogout,
    required this.onNavigateToCreatorAuth,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyBackground,
      body: currentUser == null
          ? _buildGuestView(context)
          : _buildLoggedInView(context, currentUser!),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    // ... (This part remains the same as your existing ProfileScreen)
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(FontAwesomeIcons.userCircle, size: 70, color: AppColors.iconGrey),
            const SizedBox(height: 24),
            Text(
              'My Account',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading1.copyWith(color: AppColors.primaryText, fontSize: 26),
            ),
            const SizedBox(height: 10),
            const Text(
              'Log in or sign up to access your digital assets, downloads, and more.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: onLogin,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Log In', style: AppTextStyles.buttonText),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRegister,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Sign Up', style: AppTextStyles.buttonText),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: onNavigateToCreatorAuth, // This will now trigger BecomeACreator or Creator Auth
              child: const Text(
                'Are you a Creator? Get Started', // Updated text
                style: TextStyle(color: AppColors.accentLight, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoggedInView(BuildContext context, UserModel user) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.bodyBackground,
          elevation: 0,
          centerTitle: true,
          pinned: true,
          title: const Text('My Account', style: AppTextStyles.heading2),
          automaticallyImplyLeading: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton(
                onPressed: onLogout,
                child: const Text('Sign Out', style: TextStyle(color: AppColors.priceRed, fontWeight: FontWeight.w500, fontSize: 14)),
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.accent.withOpacity(0.8),
                  backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                      ? CachedNetworkImageProvider(user.avatarUrl!)
                      : null,
                  child: user.avatarUrl == null || user.avatarUrl!.isEmpty
                      ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                  )
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: AppTextStyles.heading1.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(color: AppColors.secondaryText, fontSize: 15),
                ),
                if (user.role == 'creator')
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Chip(
                      avatar: const Icon(FontAwesomeIcons.crown, size: 12, color: AppColors.accentLight),
                      label: const Text('Creator Account'),
                      backgroundColor: AppColors.accentLight.withOpacity(0.15),
                      labelStyle: const TextStyle(color: AppColors.accentLight, fontWeight: FontWeight.w500, fontSize: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                const SizedBox(height: 32),
                _buildProfileMenuItem(
                    context,
                    icon: FontAwesomeIcons.solidFloppyDisk,
                    text: 'My Downloads',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: "My Downloads")));
                    }
                ),
                _buildProfileMenuItem(
                    context,
                    icon: FontAwesomeIcons.receipt,
                    text: 'Purchase History',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: "Purchase History")));
                    }
                ),
                if (user.role == 'creator') // <-- SHOW "MY UPLOADS" FOR CREATORS
                  _buildProfileMenuItem(
                      context,
                      icon: FontAwesomeIcons.cloudUploadAlt, // Changed icon
                      text: 'My Uploads',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MyUploadsScreen(currentUser: user),
                          ),
                        );
                      }
                  ),
                if (user.role != 'creator') // <-- SHOW "BECOME A CREATOR" FOR USERS
                  _buildProfileMenuItem(
                    context,
                    icon: FontAwesomeIcons.rocket,
                    text: 'Become a Creator',
                    onTap: onNavigateToCreatorAuth, // This should trigger the BecomeACreatorScreen flow via MainScreenController
                  ),
                _buildProfileMenuItem(
                    context,
                    icon: FontAwesomeIcons.solidHeart,
                    text: 'Wishlist',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: "My Wishlist")));
                    }
                ),
                _buildProfileMenuItem(
                    context,
                    icon: FontAwesomeIcons.userGear,
                    text: 'Account Settings',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PlaceholderScreen(title: "Account Settings")));
                    }
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileMenuItem(BuildContext context, {required IconData icon, required String text, required VoidCallback onTap}) {
    return Card(
      elevation: 0.8,
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: AppColors.cardBackground,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.accent, size: 18),
        ),
        title: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.primaryText, fontSize: 15)),
        trailing: const Icon(FontAwesomeIcons.chevronRight, size: 14, color: AppColors.secondaryText),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
