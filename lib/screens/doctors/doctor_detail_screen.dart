import 'package:flutter/material.dart';
import '../../models/doctor_model.dart';
import '../../repositories/doctor_repository.dart';
import '../../routes/app_routes.dart';

class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  final _repo = DoctorRepository();
  DoctorModel? _doctor;
  bool _loading = true;
  String? _err;

  Future<void> _load(String id) async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final d = await _repo.getDoctorById(id);
      if (d == null) throw Exception('Không tìm thấy bác sĩ');
      setState(() => _doctor = d);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final doctorId = ModalRoute.of(context)!.settings.arguments as String;
    _load(doctorId);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_err != null) {
      return Scaffold(appBar: AppBar(title: const Text('Chi tiết bác sĩ')), body: Center(child: Text(_err!)));
    }

    final d = _doctor!;
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết bác sĩ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.fullName, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text('Specialization: ${d.specialization}'),
                Text('Rating: ⭐ ${d.rating.toStringAsFixed(1)}'),
                Text('Experience: ${d.experience} years'),
                Text('Fee: ${d.consultationFee.toStringAsFixed(0)}'),
                const SizedBox(height: 10),
                Text('Days: ${d.availableDays.join(', ')}'),
                const SizedBox(height: 6),
                Text('Slots: ${d.availableTimeSlots.join(', ')}'),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.createAppointment, arguments: d.doctorId),
                    icon: const Icon(Icons.add),
                    label: const Text('Đặt lịch hẹn'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
