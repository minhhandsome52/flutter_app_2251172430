import 'package:flutter/material.dart';
import '../../models/doctor_model.dart';
import '../../repositories/appointment_repository.dart';
import '../../repositories/doctor_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';

class CreateAppointmentScreen extends StatefulWidget {
  const CreateAppointmentScreen({super.key});

  @override
  State<CreateAppointmentScreen> createState() => _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _apptRepo = AppointmentRepository();
  final _doctorRepo = DoctorRepository();

  DoctorModel? _doctor;
  bool _loadingDoctor = true;

  DateTime? _date;
  String? _time;
  final _reason = TextEditingController();
  bool _submitting = false;

  Future<void> _loadDoctor(String doctorId) async {
    setState(() => _loadingDoctor = true);
    final d = await _doctorRepo.getDoctorById(doctorId);
    setState(() {
      _doctor = d;
      _loadingDoctor = false;
      _time = null;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final doctorId = ModalRoute.of(context)!.settings.arguments as String;
    _loadDoctor(doctorId);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1),
      initialDate: _date ?? now,
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _time = null;
    });
  }

  Future<void> _submit() async {
    final pid = SessionService.instance.patientId;
    if (pid == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bạn chưa đăng nhập.')));
      return;
    }
    if (_doctor == null) return;
    if (_date == null || _time == null || _reason.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chọn ngày/giờ và nhập lý do')));
      return;
    }

    setState(() => _submitting = true);
    try {
      final id = await _apptRepo.createAppointment(
        patientId: pid,
        doctorId: _doctor!.doctorId,
        date: _date!,
        time: _time!,
        reason: _reason.text,
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.appointmentDetail, (_) => false, arguments: id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingDoctor) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_doctor == null) {
      return Scaffold(appBar: AppBar(title: const Text('Đặt lịch')), body: const Center(child: Text('Không tìm thấy bác sĩ')));
    }

    final d = _doctor!;
    final dateText = _date == null ? 'Chưa chọn' : _date!.toString().split(' ').first;

    return Scaffold(
      appBar: AppBar(title: const Text('Đặt lịch hẹn')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Doctor: ${d.fullName}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('Ngày hẹn: $dateText')),
                OutlinedButton(onPressed: _submitting ? null : _pickDate, child: const Text('Chọn ngày')),
              ],
            ),
            const SizedBox(height: 12),
            Text('Chọn giờ: ${d.availableTimeSlots.join(', ')}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: d.availableTimeSlots.map((t) {
                return ChoiceChip(
                  label: Text(t),
                  selected: _time == t,
                  onSelected: _date == null || _submitting ? null : (_) => setState(() => _time = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reason,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Lý do khám', border: OutlineInputBorder()),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                    : const Text('Tạo appointment (scheduled)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
