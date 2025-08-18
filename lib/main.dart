import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:login_signup/core/data/models/user_model.dart';
import 'package:login_signup/home/homescreent.dart';
import 'package:provider/provider.dart';
import 'package:login_signup/services/auth_service.dart';
import 'package:login_signup/services/appointment_service.dart';
import 'package:login_signup/view_models/auth_view_model.dart';
import 'package:login_signup/view_models/appointment_view_model.dart';
import 'package:login_signup/views/auth/signin_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
        Provider<AppointmentService>(create: (_) => AppointmentService()),
        ChangeNotifierProvider(
          create: (context) => AuthViewModel(context.read<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (context) => AppointmentViewModel(context.read<AppointmentService>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: AuthChecker(),
      ),
    );
  }
}

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    
    return StreamBuilder<UserModel?>(
      stream: auth.userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        final user = snapshot.data;
        return user == null ? const SignInScreen() : const HomeScreen();
      },
    );
  }
}