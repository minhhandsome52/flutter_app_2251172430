import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final pid = SessionService.instance.patientId;
      Navigator.pushReplacementNamed(context, pid == null ? AppRoutes.login : AppRoutes.doctors);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
