import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login_signup/core/data/models/user_model.dart';
import 'package:login_signup/home/homescreent.dart';
import 'package:login_signup/services/auth_service.dart';
import 'package:login_signup/view_models/auth_view_model.dart';
import 'package:login_signup/views/auth/signin_screen.dart';

// If using Firebase, uncomment:
// import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Uncomment if using Firebase:
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider(
          create: (context) => AuthViewModel(context.read<AuthService>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SignInScreen(),
      ),
    );
  }
}
