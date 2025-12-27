import 'package:flutter/material.dart';
import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../repositories/appointment_repository.dart';
import '../../repositories/doctor_repository.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key});

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  final _repo = AppointmentRepository();
  final _doctorRepo = DoctorRepository();

  AppointmentModel? _appt;
  DoctorModel? _doctor;

  bool _loading = true;
  bool _actionLoading = false;
  String? _err;

  final _diagCtrl = TextEditingController();
  final _presCtrl = TextEditingController();

  @override
  void dispose() {
    _diagCtrl.dispose();
    _presCtrl.dispose();
    super.dispose();
  }

  Future<void> _load(String id) async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final a = await _repo.getById(id);
      if (a == null) throw Exception('Không tìm thấy appointment');
      final d = await _doctorRepo.getDoctorById(a.doctorId);

      setState(() {
        _appt = a;
        _doctor = d;
        _diagCtrl.text = a.diagnosis ?? '';
        _presCtrl.text = a.prescription ?? '';
      });
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appointmentId = ModalRoute.of(context)!.settings.arguments as String;
    _load(appointmentId);
  }

  Future<void> _confirm() async {
    if (_appt == null) return;
    setState(() => _actionLoading = true);
    try {
      await _repo.confirmAppointment(_appt!.appointmentId);
      await _load(_appt!.appointmentId);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _cancel() async {
    if (_appt == null) return;
    setState(() => _actionLoading = true);
    try {
      await _repo.cancelAppointment(_appt!.appointmentId);
      await _load(_appt!.appointmentId);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _complete() async {
    if (_appt == null) return;
    if (_diagCtrl.text.trim().isEmpty || _presCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nhập diagnosis + prescription')));
      return;
    }
    setState(() => _actionLoading = true);
    try {
      await _repo.completeAppointment(
        appointmentId: _appt!.appointmentId,
        diagnosis: _diagCtrl.text,
        prescription: _presCtrl.text,
      );
      await _load(_appt!.appointmentId);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_err != null) {
      return Scaffold(appBar: AppBar(title: const Text('Chi tiết lịch hẹn')), body: Center(child: Text(_err!)));
    }

    final a = _appt!;
    final doctorName = _doctor?.fullName ?? 'Unknown doctor';
    final date = a.appointmentDate.toDate().toString().split(' ').first;

    final canConfirm = a.status == 'scheduled';
    final canCancel = a.status == 'scheduled' || a.status == 'confirmed';
    final canComplete = a.status == 'confirmed';

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết lịch hẹn')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Doctor: $doctorName', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('Date: $date'),
            Text('Time: ${a.appointmentTime}'),
            Text('Status: ${a.status}'),
            const SizedBox(height: 10),
            Text('Reason: ${a.reason}'),
            const SizedBox(height: 14),
            TextField(
              controller: _diagCtrl,
              decoration: const InputDecoration(labelText: 'Diagnosis', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _presCtrl,
              decoration: const InputDecoration(labelText: 'Prescription', border: OutlineInputBorder()),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _actionLoading || !canCancel ? null : _cancel,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _actionLoading || !canConfirm ? null : _confirm,
                    child: const Text('Confirm'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _actionLoading || !canComplete ? null : _complete,
                    child: _actionLoading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                        : const Text('Complete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
