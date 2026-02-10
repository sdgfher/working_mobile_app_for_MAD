import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _authService = AuthService();

  bool _isVerifyingCurrent = true; // Phase 1: Verify Current
  String? _validatedEmail;

  void _handleAction() {
    final input = _passController.text;
    final email = _emailController.text.trim();

    if (_isVerifyingCurrent) {
      // Step 1: Verify Current Password
      final result = _authService.login(email, input);
      if (result == 'success') {
        setState(() {
          _isVerifyingCurrent = false;
          _validatedEmail = email;
          _passController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your new password')),
        );
      } else {
        _showError('Invalid email or current password');
      }
    } else {
      // Step 2: Set New Password
      if (input.length < 6) {
        _showError('Password too short');
        return;
      }
      _authService.updatePassword(_validatedEmail!, input);
      Navigator.pop(context); // Go back to login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully!')),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Reset Password'),
          backgroundColor: Colors.green.shade700),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            if (_isVerifyingCurrent)
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Confirm Email'),
              ),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: InputDecoration(
                labelText:
                    _isVerifyingCurrent ? 'Current Password' : 'New Password',
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleAction,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700),
                child: Text(_isVerifyingCurrent ? 'Verify' : 'Update Password',
                    style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
