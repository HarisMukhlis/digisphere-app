// lib/widgets/auth_form.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:digisphere_app/utils/app_colors.dart';

class AuthForm extends StatefulWidget {
  final bool isLoginForm;
  // intendedRole and onRoleChange are no longer needed here as the form is now unified
  // final String intendedRole;
  // final void Function(String newRole) onRoleChange;
  final void Function(
      String email,
      String password,
      String? name,
      bool isLogin,
      String role, // This will always be 'user' for sign-up from this form
      bool agreeToTerms,
      bool receivePromos,
      ) submitFn;
  final VoidCallback switchAuthMode;
  final bool isLoading;

  const AuthForm({
    super.key,
    required this.isLoginForm,
    // required this.intendedRole,
    required this.submitFn,
    required this.switchAuthMode,
    // required this.onRoleChange,
    required this.isLoading,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  String _userEmail = '';
  String _userPassword = '';
  String _userName = '';
  bool _agreeToTerms = false;
  bool _receivePromos = false;
  // _currentRole is no longer needed here as the form is unified for 'user' role sign-up

  void _trySubmit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    FocusScope.of(context).unfocus();

    if (widget.isLoading) return;

    // T&C check only for user sign up (which is the only type of sign-up this form handles now)
    if (!widget.isLoginForm && !_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must agree to the Terms and Conditions and Privacy Policy.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (isValid) {
      _formKey.currentState?.save();
      widget.submitFn(
        _userEmail.trim(),
        _userPassword.trim(),
        widget.isLoginForm ? null : _userName.trim(),
        widget.isLoginForm,
        'user', // For sign-up, role is always 'user' from this form
        _agreeToTerms,
        _receivePromos,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!widget.isLoginForm)
            TextFormField(
              key: const ValueKey('name'),
              autocorrect: false,
              textCapitalization: TextCapitalization.words,
              enableSuggestions: false,
              validator: (value) {
                if (value == null || value.isEmpty || value.length < 3) {
                  return 'Please enter at least 3 characters.';
                }
                return null;
              },
              decoration: const InputDecoration(labelText: 'Full Name'),
              onSaved: (value) {
                _userName = value ?? '';
              },
              readOnly: widget.isLoading,
            ),
          if (!widget.isLoginForm) const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('email'),
            autocorrect: false,
            textCapitalization: TextCapitalization.none,
            enableSuggestions: false,
            validator: (value) {
              if (value == null || value.isEmpty || !value.contains('@')) {
                return 'Please enter a valid email address.';
              }
              return null;
            },
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address'),
            onSaved: (value) {
              _userEmail = value ?? '';
            },
            readOnly: widget.isLoading,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('password'),
            validator: (value) {
              if (value == null || value.isEmpty || value.length < 7) {
                return 'Password must be at least 7 characters long.';
              }
              return null;
            },
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            onSaved: (value) {
              _userPassword = value ?? '';
            },
            readOnly: widget.isLoading,
          ),
          const SizedBox(height: 20),
          // T&C and Promo checkboxes only for sign-up mode
          if (!widget.isLoginForm) ...[
            CheckboxListTile(
              title: RichText(
                text: TextSpan(
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                          text: 'Terms and Conditions',
                          style: const TextStyle(color: AppColors.accent, decoration: TextDecoration.underline),
                          recognizer: TapGestureRecognizer()..onTap = widget.isLoading ? null : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Navigate to T&C page (Not implemented)')),
                            );
                          }
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                          text: 'Privacy Policy',
                          style: const TextStyle(color: AppColors.accent, decoration: TextDecoration.underline),
                          recognizer: TapGestureRecognizer()..onTap = widget.isLoading ? null : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Navigate to Privacy Policy page (Not implemented)')),
                            );
                          }
                      ),
                      const TextSpan(text: '. (Required)'),
                    ]
                ),
              ),
              value: _agreeToTerms,
              onChanged: widget.isLoading ? null : (bool? newValue) {
                setState(() {
                  _agreeToTerms = newValue ?? false;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
            CheckboxListTile(
              title: Text(
                'Receive promotional emails and updates (optional).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
              ),
              value: _receivePromos,
              onChanged: widget.isLoading ? null : (bool? newValue) {
                setState(() {
                  _receivePromos = newValue ?? false;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
            const SizedBox(height: 20),
          ],
          ElevatedButton(
            onPressed: widget.isLoading ? null : _trySubmit,
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)
            ),
            child: widget.isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
            )
                : Text(widget.isLoginForm ? 'Log In' : 'Sign Up'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: widget.isLoading ? null : widget.switchAuthMode,
            child: Text(
              widget.isLoginForm
                  ? 'Don\'t have an account? Sign Up'
                  : 'Already have an account? Log In',
            ),
          ),
          // The links to "Log In/Sign Up as Creator" are removed.
          // This will be handled by a separate "Become a Creator" flow elsewhere (e.g. Profile screen).
        ],
      ),
    );
  }
}
