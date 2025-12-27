import '../models/patient_model.dart';
import '../services/firestore_service.dart';

class PatientRepository {
  final _col = FirestoreService.instance.colPatients();

  Future<String> addPatient(PatientModel model) async {
    final doc = _col.doc();
    await doc.set(model.toMap());
    return doc.id;
  }

  Future<PatientModel?> getPatientById(String patientId) async {
    final doc = await _col.doc(patientId).get();
    if (!doc.exists) return null;
    return PatientModel.fromDoc(doc);
  }

  Stream<List<PatientModel>> watchPatients() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
          (s) => s.docs.map(PatientModel.fromDoc).toList(),
        );
  }

  Future<void> updatePatient(String patientId, Map<String, dynamic> data) async {
    await _col.doc(patientId).update(data);
  }

  Future<void> deletePatientIfNoScheduled(String patientId) async {
    final appt = await FirestoreService.instance
        .colAppointments()
        .where('patientId', isEqualTo: patientId)
        .where('status', isEqualTo: 'scheduled')
        .limit(1)
        .get();

    if (appt.docs.isNotEmpty) {
      throw Exception('Patient còn lịch hẹn trạng thái scheduled.');
    }
    await _col.doc(patientId).delete();
  }

  // Login đơn giản theo đề: email + phoneNumber
  Future<PatientModel?> loginByEmailPhone(String email, String phone) async {
    final q = await _col
        .where('email', isEqualTo: email.trim())
        .where('phoneNumber', isEqualTo: phone.trim())
        .limit(1)
        .get();

    if (q.docs.isEmpty) return null;
    return PatientModel.fromDoc(q.docs.first);
  }
}
