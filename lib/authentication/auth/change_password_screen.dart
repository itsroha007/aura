import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _authService = AuthService();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _loading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateCurrent(String? v) {
    if (v == null || v.isEmpty) return 'Enter your current password';
    return null;
  }

  String? _validateNew(String? v) {
    if (v == null || v.isEmpty) return 'Enter a new password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    if (v == _currentController.text) {
      return 'New password must be different';
    }
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != _newController.text) return 'Passwords do not match';
    return null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _update() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _authService.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      _showMessage('Password updated successfully!');
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showMessage(AuthService.messageFor(e));
    } catch (_) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration({
    required String hint,
    required bool hidden,
    required VoidCallback onToggle,
  }) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF75677D)),
      prefixIcon: const Icon(
        Icons.lock_outline_rounded,
        color: AppColors.purple,
        size: 21,
      ),
      suffixIcon: IconButton(
        icon: Icon(
          hidden
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: const Color(0xFFB3A5CF),
        ),
        onPressed: onToggle,
      ),
      filled: true,
      fillColor: const Color(0xFFF6F1FD),
      contentPadding: const EdgeInsets.symmetric(vertical: 17),
      enabledBorder: border(const Color(0xFFE0D4F5), 1.5),
      focusedBorder: border(AppColors.purple, 2),
      errorBorder: border(Colors.redAccent, 1.5),
      focusedErrorBorder: border(Colors.redAccent, 2),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 215,
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 130,
              height: 130,
              decoration: const BoxDecoration(
                color: Color(0x99CDBEF0),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 110,
            left: -30,
            child: Container(
              width: 75,
              height: 75,
              decoration: const BoxDecoration(
                color: Color(0x88F8C8D4),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF7952B8),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const Positioned(
            top: 34,
            left: 0,
            right: 0,
            child: Icon(
              Icons.spa_rounded,
              color: AppColors.purple,
              size: 28,
            ),
          ),
          Positioned(
            top: 65,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 135,
                height: 135,
                decoration: const BoxDecoration(
                  color: Color(0xFFFBE3E6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  size: 80,
                  color: AppColors.purple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Change password',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Color(0xFF252034),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Keep your account safe.',
              style: TextStyle(fontSize: 15, color: Color(0xFF75677D)),
            ),
            const SizedBox(height: 25),
            TextFormField(
              controller: _currentController,
              obscureText: _hideCurrent,
              validator: _validateCurrent,
              decoration: _decoration(
                hint: 'Current password',
                hidden: _hideCurrent,
                onToggle: () =>
                    setState(() => _hideCurrent = !_hideCurrent),
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _newController,
              obscureText: _hideNew,
              validator: _validateNew,
              decoration: _decoration(
                hint: 'New password',
                hidden: _hideNew,
                onToggle: () => setState(() => _hideNew = !_hideNew),
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _confirmController,
              obscureText: _hideConfirm,
              validator: _validateConfirm,
              decoration: _decoration(
                hint: 'Confirm password',
                hidden: _hideConfirm,
                onToggle: () =>
                    setState(() => _hideConfirm = !_hideConfirm),
              ),
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _update,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFA68AD0),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Update password',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.check_rounded, size: 23),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEBDDF7),
              Color(0xFFF8E4ED),
              Color(0xFFFFD8D9),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.purple, width: 5),
                borderRadius: BorderRadius.circular(48),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(42),
                child: Container(
                  color: const Color(0xFFE7DDF8),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [_header(), _form()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}