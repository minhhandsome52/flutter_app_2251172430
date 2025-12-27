import 'package:flutter/material.dart';
import '../../models/appointment_model.dart';
import '../../repositories/appointment_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';

class AppointmentsListScreen extends StatefulWidget {
  const AppointmentsListScreen({super.key});

  @override
  State<AppointmentsListScreen> createState() => _AppointmentsListScreenState();
}

class _AppointmentsListScreenState extends State<AppointmentsListScreen> {
  final _repo = AppointmentRepository();
  String _statusFilter = '';

  @override
  Widget build(BuildContext context) {
    final pid = SessionService.instance.patientId;
    if (pid == null) {
      return Scaffold(appBar: AppBar(title: const Text('Lịch hẹn')), body: const Center(child: Text('Bạn chưa đăng nhập.')));
    }

    final statuses = ['', 'scheduled', 'confirmed', 'completed', 'canceled', 'no_show'];

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch hẹn của tôi')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _statusFilter,
              decoration: const InputDecoration(labelText: 'Filter theo status'),
              items: statuses
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.isEmpty ? 'All' : s)))
                  .toList(),
              onChanged: (v) => setState(() => _statusFilter = v ?? ''),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<AppointmentModel>>(
                stream: _repo.watchAppointmentsByPatient(pid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) return Center(child: Text('Lỗi: ${snapshot.error}'));

                  var list = snapshot.data ?? [];
                  if (_statusFilter.isNotEmpty) {
                    list = list.where((a) => a.status == _statusFilter).toList();
                  }
                  if (list.isEmpty) return const Center(child: Text('Chưa có lịch hẹn.'));

                  return ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final a = list[i];
                      final date = a.appointmentDate.toDate().toString().split(' ').first;
                      return ListTile(
                        title: Text('Date: $date • Time: ${a.appointmentTime}'),
                        subtitle: Text('Status: ${a.status} • Reason: ${a.reason}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.appointmentDetail, arguments: a.appointmentId),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
