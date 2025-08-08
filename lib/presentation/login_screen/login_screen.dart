import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import './widgets/hello_kitty_logo_widget.dart';
import './widgets/login_form_widget.dart';
import './widgets/social_login_widget.dart';
import './widgets/biometric_login_widget.dart';
import './widgets/signup_link_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  void _checkAuthState() async {
    // Check if user is already authenticated
    if (AuthService.instance.isAuthenticated) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  Future<void> _handleLogin(String email, String password) async {
    setState(() => _isLoading = true);

    try {
      await AuthService.instance.signIn(email: email, password: password);

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: $error'),
            backgroundColor: AppTheme.errorLight,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      await AuthService.instance.signInWithGoogle();

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google login failed: $error'),
            backgroundColor: AppTheme.errorLight,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 8.h),

              // Hello Kitty Logo
              HelloKittyLogoWidget(),

              SizedBox(height: 6.h),

              // Welcome Text
              Text(
                'Welcome Back! 💕',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  color: AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 2.h),

              Text(
                'Sign in to manage your cute spreadsheets',
                style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondaryLight,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 4.h),

              // Login Form
              LoginFormWidget(
                onLogin: _handleLogin,
                isLoading: _isLoading,
              ),

              SizedBox(height: 3.h),

              // Social Login
              SocialLoginWidget(
                onGoogleLogin: _handleGoogleLogin,
                onAppleLogin: () {},
                isLoading: _isLoading,
              ),

              SizedBox(height: 3.h),

              // Biometric Login (if available)
              BiometricLoginWidget(
                onBiometricSuccess: () => Navigator.pushReplacementNamed(context, '/dashboard'),
              ),

              SizedBox(height: 4.h),

              // Sign Up Link
              SignupLinkWidget(
                onSignupTap: () => Navigator.pushNamed(context, '/signup'),
              ),

              SizedBox(height: 2.h),

              // Demo Account Info
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.primaryVariantLight.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryLight.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.primaryLight,
                          size: 5.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Demo Account',
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            color: AppTheme.primaryLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Email: admin@hellokittybookkeeper.com\nPassword: HelloKitty123!',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryLight,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}