import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';

/*
  This widget checks the authentication state of the user.
  If the user is logged in, it shows the HomePage.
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
          return const Center(child: CircularProgressIndicator());
        }

        // logged in
        if (snapshot.hasData) {
          return const HomePage();
        }

        // not logged in
        return const LoginPage();
      },
    );
  }
}
