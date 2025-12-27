import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';
import '../services/firestore_service.dart';

class DoctorRepository {
  final _col = FirestoreService.instance.colDoctors();

  Future<String> addDoctor(DoctorModel model) async {
    final doc = _col.doc();
    await doc.set(model.toMap());
    return doc.id;
  }

  Future<DoctorModel?> getDoctorById(String doctorId) async {
    final doc = await _col.doc(doctorId).get();
    if (!doc.exists) return null;
    return DoctorModel.fromDoc(doc);
  }

  Stream<List<DoctorModel>> watchDoctors() {
    return _col.orderBy('rating', descending: true).snapshots().map(
          (s) => s.docs.map(DoctorModel.fromDoc).toList(),
        );
  }

  Future<List<DoctorModel>> searchDoctors({String? name, String? specialization}) async {
    Query<Map<String, dynamic>> q = _col;

    if (specialization != null && specialization.trim().isNotEmpty) {
      q = q.where('specialization', isEqualTo: specialization.trim());
    }

    final snap = await q.get();
    var list = snap.docs.map(DoctorModel.fromDoc).toList();

    if (name != null && name.trim().isNotEmpty) {
      final key = name.toLowerCase().trim();
      list = list.where((d) => d.fullName.toLowerCase().contains(key)).toList();
    }
    return list;
  }

  Future<List<DoctorModel>> getAvailableDoctors(String date, String time) async {
    final snap = await _col.where('availableTimeSlots', arrayContains: time).get();
    return snap.docs.map(DoctorModel.fromDoc).toList();
  }
}
