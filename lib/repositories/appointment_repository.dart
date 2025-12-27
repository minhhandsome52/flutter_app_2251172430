import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment_model.dart';
import '../services/firestore_service.dart';

class AppointmentRepository {
  final _col = FirestoreService.instance.colAppointments();

  Timestamp _dateOnlyTs(DateTime d) {
    final only = DateTime(d.year, d.month, d.day);
    return Timestamp.fromDate(only);
  }

  Future<String> createAppointment({
    required String patientId,
    required String doctorId,
    required DateTime date,
    required String time,
    required String reason,
  }) async {
    final now = DateTime.now();
    final onlyDate = DateTime(date.year, date.month, date.day);
    final onlyToday = DateTime(now.year, now.month, now.day);

    if (onlyDate.isBefore(onlyToday)) {
      throw Exception('Ngày đặt lịch không được ở quá khứ.');
    }

    final tsDate = _dateOnlyTs(date);

    // Check trùng lịch doctor + date + time (chỉ khi còn hiệu lực)
    final dup = await _col
        .where('doctorId', isEqualTo: doctorId)
        .where('appointmentDate', isEqualTo: tsDate)
        .where('appointmentTime', isEqualTo: time)
        .where('status', whereIn: ['scheduled', 'confirmed'])
        .limit(1)
        .get();

    if (dup.docs.isNotEmpty) {
      throw Exception('Time slot đã có lịch hẹn.');
    }

    final doc = _col.doc();
    final model = AppointmentModel(
      appointmentId: doc.id,
      patientId: patientId,
      doctorId: doctorId,
      appointmentDate: tsDate,
      appointmentTime: time,
      reason: reason.trim(),
      status: 'scheduled',
    );

    await doc.set(model.toMap());
    return doc.id;
  }

  Future<void> confirmAppointment(String appointmentId) async {
    await _col.doc(appointmentId).update({
      'status': 'confirmed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeAppointment({
    required String appointmentId,
    required String diagnosis,
    required String prescription,
  }) async {
    await _col.doc(appointmentId).update({
      'status': 'completed',
      'diagnosis': diagnosis.trim(),
      'prescription': prescription.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await _col.doc(appointmentId).update({
      'status': 'canceled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<AppointmentModel>> watchAppointmentsByPatient(String patientId) {
    return _col
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AppointmentModel.fromDoc).toList());
  }

  Future<AppointmentModel?> getById(String appointmentId) async {
    final doc = await _col.doc(appointmentId).get();
    if (!doc.exists) return null;
    return AppointmentModel.fromDoc(doc);
  }
}
