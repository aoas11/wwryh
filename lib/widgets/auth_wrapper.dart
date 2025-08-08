import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../routes/app_routes.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  late final Stream<AuthState> _authStateStream;

  @override
  void initState() {
    super.initState();
    _authStateStream = AuthService.instance.authStateChanges;
    _checkInitialAuthState();
  }

  Future<void> _checkInitialAuthState() async {
    // Add a small delay to ensure Supabase is fully initialized
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildSplashScreen();
    }

    return StreamBuilder<AuthState>(
        stream: _authStateStream,
        initialData: null,
        builder: (context, snapshot) {
          // Show loading during auth state changes
          if (snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null) {
            return _buildSplashScreen();
          }

          final isAuthenticated = AuthService.instance.isAuthenticated;

          if (isAuthenticated) {
            return _buildAuthenticatedApp();
          } else {
            return _buildUnauthenticatedApp();
          }
        });
  }

  Widget _buildSplashScreen() {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
            backgroundColor: const Color(0xFFFFF0F5),
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  // Hello Kitty loading animation
                  Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFB6C1),
                          borderRadius: BorderRadius.circular(60),
                          boxShadow: [
                            BoxShadow(
                                color: const Color(0xFFFF69B4).withAlpha(77),
                                blurRadius: 20,
                                offset: const Offset(0, 10)),
                          ]),
                      child: const Icon(Icons.pets,
                          size: 60, color: Colors.white)),
                  const SizedBox(height: 32),
                  const Text('Hello Kitty Bookkeeper',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D2D2D))),
                  const SizedBox(height: 16),
                  const Text('Loading your cute spreadsheets... 💕',
                      style: TextStyle(fontSize: 16, color: Color(0xFF666666))),
                  const SizedBox(height: 32),
                  const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFFFF69B4))),
                ]))));
  }

  Widget _buildAuthenticatedApp() {
    return MaterialApp(
        title: 'hello_kitty_bookkeeper',
        debugShowCheckedModeBanner: false,
        routes: AppRoutes.routes,
        builder: (context, child) {
          return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!);
        });
  }

  Widget _buildUnauthenticatedApp() {
    return MaterialApp(
        title: 'hello_kitty_bookkeeper',
        debugShowCheckedModeBanner: false,
        routes: AppRoutes.routes,
        builder: (context, child) {
          return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!);
        });
  }
}
