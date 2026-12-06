import 'package:flutter/material.dart';
import '../theme.dart';
import 'auth_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // Button with an icon (same look as before).
  Widget _button(BuildContext context,
      {required String text,
        required IconData icon,
        required bool isSignUp,
        bool soft = false}) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AuthScreen(isSignUp: isSignUp)),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: soft ? kSoft : kPrimary,
          foregroundColor: soft ? kPrimary : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          textStyle:
          const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        icon: Icon(icon, size: 20),
        label: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Text('AI Career Mate',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: kPrimary,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Find the career that fits you',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 8),
                    Text(
                      'Take a short skills quiz. Get career matches, a learning plan, a resume and interview practice.',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _button(context,
                  text: 'Create account',
                  icon: Icons.person_add_alt_1,
                  isSignUp: true),
              const SizedBox(height: 10),
              _button(context,
                  text: 'I already have an account',
                  icon: Icons.login,
                  isSignUp: false,
                  soft: true),
            ],
          ),
        ),
      ),
    );
  }
}