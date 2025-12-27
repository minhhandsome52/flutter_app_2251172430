import 'package:flutter/material.dart';
import '../../models/patient_model.dart';
import '../../repositories/patient_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _repo = PatientRepository();

  final _email = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _address = TextEditingController();
  final _blood = TextEditingController();

  String _gender = 'male';
  final Set<String> _allergies = {};
  bool _loading = false;

  Future<void> _register() async {
    if (_email.text.trim().isEmpty ||
        _fullName.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _dob.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập đủ email, họ tên, sđt, ngày sinh')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final model = PatientModel(
        patientId: '',
        email: _email.text.trim(),
        fullName: _fullName.text.trim(),
        phoneNumber: _phone.text.trim(),
        dateOfBirth: _dob.text.trim(),
        gender: _gender,
        address: _address.text.trim(),
        bloodType: _blood.text.trim(),
        allergies: _allergies.toList(),
        emergencyContact: null,
      );

      final id = await _repo.addPatient(model);
      await SessionService.instance.setPatientId(id);

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.doctors, (_) => false);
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
    _fullName.dispose();
    _phone.dispose();
    _dob.dispose();
    _address.dispose();
    _blood.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allergyOptions = ['Seafood', 'Dust', 'Pollen', 'Milk', 'Penicillin'];

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký bệnh nhân')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: _fullName, decoration: const InputDecoration(labelText: 'Họ và tên')),
            const SizedBox(height: 12),
            TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Số điện thoại')),
            const SizedBox(height: 12),
            TextField(controller: _dob, decoration: const InputDecoration(labelText: 'Ngày sinh (YYYY-MM-DD)')),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _gender,
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => setState(() => _gender = v ?? 'male'),
              decoration: const InputDecoration(labelText: 'Giới tính'),
            ),

            const SizedBox(height: 12),
            TextField(controller: _address, decoration: const InputDecoration(labelText: 'Địa chỉ')),
            const SizedBox(height: 12),
            TextField(controller: _blood, decoration: const InputDecoration(labelText: 'Nhóm máu (A+, O+...)')),

            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Allergies', style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allergyOptions.map((a) {
                final selected = _allergies.contains(a);
                return FilterChip(
                  label: Text(a),
                  selected: selected,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _allergies.add(a);
                      } else {
                        _allergies.remove(a);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _register,
                child: _loading
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                    : const Text('Tạo tài khoản'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
