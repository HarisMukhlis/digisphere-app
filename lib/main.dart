// lib/main.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/screens/home_screen.dart';
import 'package:digisphere_app/screens/browse_screen.dart';
import 'package:digisphere_app/screens/cart_screen.dart';
import 'package:digisphere_app/screens/profile_screen.dart';
import 'package:digisphere_app/screens/auth_screen.dart';
import 'package:digisphere_app/screens/checkout_screen.dart';
import 'package:digisphere_app/screens/upload_asset_screen.dart';
import 'package:digisphere_app/widgets/bottom_nav_bar.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/screens/become_a_creator_screen.dart';

void main() async {
  runApp(const DigiSphereApp());
}

class DigiSphereApp extends StatelessWidget {
  const DigiSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DigiSphere',
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: AppColors.bodyBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0.5,
          iconTheme: const IconThemeData(color: AppColors.primaryText),
          titleTextStyle: TextStyle(
            color: AppColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          surfaceTintColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          primary: AppColors.accent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            )
        ),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500),
            )
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: AppColors.lightGrey),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const MainScreenController(),
    );
  }
}

class MainScreenController extends StatefulWidget {
  const MainScreenController({super.key});

  @override
  State<MainScreenController> createState() => _MainScreenControllerState();
}

class _MainScreenControllerState extends State<MainScreenController> {
  int _selectedIndex = 0;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    print("[MainScreenController] initState: _currentUser is ${_currentUser?.email}");
  }

  void _updateUser(UserModel? user) {
    print("[MainScreenController] _updateUser called with user: ${user?.email}, role: ${user?.role}");
    setState(() {
      _currentUser = user;
      if (user == null) {
        globalCartItems.clear();
      }
    });
    print("[MainScreenController] After _updateUser, _currentUser is: ${_currentUser?.email}, role: ${_currentUser?.role}");
  }

  void _updateCartCountCallback(int count) {
    print("[MainScreenController] _updateCartCountCallback received: $count. Current global count: ${getGlobalCartItemCount()}");
    if (mounted) {
      setState(() {});
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    print("[MainScreenController] Logout called.");
    _updateUser(null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out successfully!')),
    );
  }

  void _handleAuthNavigation(String intendedRoleForPostAuthAction, String initialFormType, {String? nextRoute}) async {
    print("[MainScreenController] Navigating to AuthScreen. Post-auth action for: $intendedRoleForPostAuthAction, Form Type: $initialFormType, NextRoute: $nextRoute");

    final result = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        builder: (context) => AuthScreen(
          initialFormType: initialFormType,
        ),
      ),
    );

    print("[MainScreenController] AuthScreen result: User Email: ${result?.email}, User Name: ${result?.name}, User Role: ${result?.role}");
    if (result != null && mounted) {
      _updateUser(result);

      if (nextRoute == '/checkout' && _currentUser != null) {
        print("[MainScreenController] Navigating to CheckoutScreen after auth.");
        Navigator.push(context, MaterialPageRoute(builder: (context) => const CheckoutScreen()));
      } else if (intendedRoleForPostAuthAction == 'creator' && _currentUser != null && _currentUser!.role == 'creator') {
        print("[MainScreenController] Navigating to UploadAssetScreen after creator auth/check.");
        Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: _currentUser!.uid))); // Pass ID
      } else {
        print("[MainScreenController] Auth successful, _currentUser updated. No specific next route or condition met for immediate navigation based on intendedRoleForPostAuthAction.");
      }
    } else if (result == null && mounted) {
      print("[MainScreenController] AuthScreen returned null (e.g., user closed the modal).");
    }
  }

  void _handleFabPress() {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in or sign up to continue.')),
      );
      _handleAuthNavigation('user', 'login');
    } else if (_currentUser!.role != 'creator') {
      print("[MainScreenController] User is logged in as '${_currentUser!.role}'. Navigating to BecomeACreatorScreen.");
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BecomeACreatorScreen(currentUser: _currentUser!),
        ),
      ).then((resultFromUpgradeScreen) {
        if (resultFromUpgradeScreen is UserModel && resultFromUpgradeScreen.role == 'creator') {
          print("[MainScreenController] User successfully upgraded to creator. Updating user state.");
          _updateUser(resultFromUpgradeScreen);
          Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: _currentUser!.uid))); // Pass ID
        } else if (resultFromUpgradeScreen != null) {
          print("[MainScreenController] Upgrade screen returned but not a creator: $resultFromUpgradeScreen");
        } else {
          print("[MainScreenController] Upgrade screen returned null or was closed.");
        }
      });
    } else {
      // If already a creator
      print("[MainScreenController] User is already a creator. Navigating to UploadAssetScreen.");
      Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: _currentUser!.uid))); // Pass ID
    }
  }

  @override
  Widget build(BuildContext context) {
    print("[MainScreenController] Build method. CurrentUser: ${_currentUser?.email}, SelectedIndex: $_selectedIndex");

    final List<Widget> currentWidgetOptions = <Widget>[
      HomeScreen(
        key: const ValueKey('home_screen'),
        currentUser: _currentUser,
        onStartSelling: () {
          if (_currentUser == null) {
            _handleAuthNavigation('creator', 'login'); // Intent is to become/act as creator
          } else if (_currentUser!.role != 'creator') {
            _handleFabPress(); // Guide to become creator
          } else {
            // Already a creator, go to upload
            Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: _currentUser!.uid))); // Pass ID
          }
        },
      ),
      BrowseScreen(
          key: const ValueKey('browse_screen'),
          currentUser: _currentUser,
          filterParam: 'all_assets'
      ),
      CartScreen(
        key: ValueKey('cart_screen_${_currentUser?.uid ?? 'guest'}'),
        onProceedToCheckout: () => _handleAuthNavigation('user', 'login', nextRoute: '/checkout'),
        currentUser: _currentUser,
        onCartUpdated: _updateCartCountCallback,
      ),
      ProfileScreen(
        key: ValueKey('profile_screen_${_currentUser?.uid ?? 'guest'}'),
        currentUser: _currentUser,
        onLogin: () => _handleAuthNavigation('user', 'login'),
        onRegister: () => _handleAuthNavigation('user', 'register'),
        onLogout: _logout,
        onNavigateToCreatorAuth: () { // This button on ProfileScreen
          if (_currentUser != null && _currentUser!.role != 'creator') {
            _handleFabPress(); // Re-use FAB logic for upgrade if logged in as user
          } else if (_currentUser == null) {
            _handleAuthNavigation('creator', 'login'); // If guest, login with intent for creator
          } else if (_currentUser != null && _currentUser!.role == 'creator') {
            // If already a creator, perhaps this button navigates to their dashboard or UploadAssetScreen
            Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: _currentUser!.uid))); // Pass ID
          }
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: currentWidgetOptions,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        cartItemCount: getGlobalCartItemCount(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleFabPress,
        backgroundColor: AppColors.accent,
        tooltip: 'Add Asset / Become Creator',
        child: const Icon(Icons.add, color: Colors.white),
        shape: const CircleBorder(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
