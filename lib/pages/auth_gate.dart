import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/main_navigation.dart';
import 'login_page.dart';

/*
  This widget checks the authentication state of the user.
  If the user is logged in, it shows the MainNavigation with bottom tabs.
  If not, it shows the LoginPage.
*/

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // still loading?
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1F24),
                  const Color(0xFF0F1419),
                ],
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C8EFF)),
              ),
            ),
          );
        }

        // logged in
        if (snapshot.hasData) {
          return const MainNavigation();
        }

        // not logged in
        return const LoginPage();
      },
    );
  }
}
