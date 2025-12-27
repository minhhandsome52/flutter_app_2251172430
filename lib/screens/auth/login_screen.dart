import 'package:flutter/material.dart';
import '../../repositories/patient_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _repo = PatientRepository();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final patient = await _repo.loginByEmailPhone(_email.text, _phone.text);
      if (patient == null) throw Exception('Sai email hoặc số điện thoại.');
      await SessionService.instance.setPatientId(patient.patientId);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.doctors);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Số điện thoại')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                    : const Text('Login'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
              child: const Text('Chưa có tài khoản? Đăng ký'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.seed),
              child: const Text('Seed dữ liệu mẫu'),
            ),
            const SizedBox(height: 8),
            const Text('Login mẫu sau seed: p1@gmail.com / 0901000001', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
