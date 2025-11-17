// lib/screens/auth_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/widgets/auth_form.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/services/api_service.dart';

class AuthScreen extends StatefulWidget {
  // intendedRole and initialFormType might still be useful for setting the initial state of the modal
  // e.g., if user clicks "Login" vs "Sign Up" on ProfileScreen.
  final String initialFormType; // 'login' or 'register'

  const AuthScreen({
    super.key,
    this.initialFormType = 'login',
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoginForm = true;
  // _currentRole is no longer needed to track form's role, as it's unified.
  // The title will just be "Log In" or "Sign Up".
  bool _isLoading = false;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _isLoginForm = widget.initialFormType == 'login';
  }

  void _switchAuthMode() {
    setState(() {
      _isLoginForm = !_isLoginForm;
    });
  }

  // onRoleChange is no longer needed from AuthForm
  // void _handleRoleChange(String newRole) { ... }

  void _submitAuthForm(
      String email,
      String password,
      String? name,
      bool isLogin,
      String roleFromForm, // Will always be 'user' for sign-up from AuthForm
      bool agreeToTerms,
      bool receivePromos,
      ) async {
    setState(() {
      _isLoading = true;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    try {
      if (isLogin) {
        print('Login attempt: Email: $email');
        UserModel? loggedInUser = await _apiService.signIn(
          email: email,
          password: password,
          // No role is passed to signIn, backend determines it
        );

        if (loggedInUser != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logged in as ${loggedInUser.role} "${loggedInUser.name}" successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(loggedInUser);
        }
        // Error case is handled in catch or if loggedInUser is null (though API service throws)
      } else { // Sign Up
        if (name == null || name.isEmpty) { // Should be caught by form validator, but good to double check
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Name is required for sign up.'), backgroundColor: Colors.redAccent,),
          );
          setState(() { _isLoading = false; });
          return;
        }
        print('Sign Up attempt: Name: $name, Email: $email, Role: user');
        UserModel? newUser = await _apiService.signUp(
          name: name,
          email: email,
          password: password,
          // role is 'user' by default in ApiService.signUp or backend
          agreeToTerms: agreeToTerms,
          receivePromos: receivePromos,
        );

        if (newUser != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Signed up as "${newUser.name}" successfully! Please log in.'),
              backgroundColor: Colors.green,
            ),
          );
          // After successful sign-up, switch to login form for the user to log in
          setState(() {
            _isLoginForm = true;
          });
          // Or pop and let MainScreenController handle it, then user logs in manually.
          // For now, let's switch to login form.
          // Navigator.of(context).pop(newUser); // Or pop with the new user if you want to auto-login
        }
      }
    } catch (e) {
      if (mounted) {
        print('Error in _submitAuthForm: $e');
        String errorMessage = e.toString();
        if (e is Exception && e.toString().startsWith('Exception: ')) {
          errorMessage = e.toString().substring('Exception: '.length);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.redAccent,),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = _isLoginForm ? 'Log In' : 'Sign Up';

    return Scaffold(
      backgroundColor: AppColors.bodyBackground,
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (!_isLoading) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0),),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: AuthForm(
                isLoginForm: _isLoginForm,
                // intendedRole and onRoleChange are removed
                submitFn: _submitAuthForm,
                switchAuthMode: _switchAuthMode,
                isLoading: _isLoading,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
