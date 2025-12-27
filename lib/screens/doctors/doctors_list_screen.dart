import 'package:flutter/material.dart';
import '../../models/doctor_model.dart';
import '../../repositories/doctor_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';
import '../../constants.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final _repo = DoctorRepository();
  final _nameCtrl = TextEditingController();
  String _spec = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await SessionService.instance.clear();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final specOptions = [
      '',
      'Cardiology',
      'Dermatology',
      'Pediatrics',
      'Orthopedics',
      'General',
      'Neurology',
      'ENT',
      'Ophthalmology',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách bác sĩ - $kStudentId'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.appointments),
            icon: const Icon(Icons.calendar_month),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Tìm theo tên'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _spec,
              decoration: const InputDecoration(labelText: 'Filter theo specialization'),
              items: specOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.isEmpty ? 'All' : s)))
                  .toList(),
              onChanged: (v) => setState(() => _spec = v ?? ''),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<DoctorModel>>(
                stream: _repo.watchDoctors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) return Center(child: Text('Lỗi: ${snapshot.error}'));

                  var list = snapshot.data ?? [];
                  final key = _nameCtrl.text.trim().toLowerCase();
                  if (key.isNotEmpty) {
                    list = list.where((d) => d.fullName.toLowerCase().contains(key)).toList();
                  }
                  if (_spec.trim().isNotEmpty) {
                    list = list.where((d) => d.specialization == _spec).toList();
                  }

                  if (list.isEmpty) return const Center(child: Text('Không có bác sĩ phù hợp.'));

                  return ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _doctorTile(context, list[i]),
                  );
                },
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.seed),
        icon: const Icon(Icons.data_object),
        label: const Text('Seed'),
      ),
    );
  }

  Widget _doctorTile(BuildContext context, DoctorModel d) {
    return ListTile(
      title: Text(d.fullName),
      subtitle: Text('${d.specialization} • ⭐ ${d.rating.toStringAsFixed(1)}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: d.doctorId),
    );
  }
}
