import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String appointmentId;
  final String patientId;
  final String doctorId;

  final Timestamp appointmentDate; // date only
  final String appointmentTime; // "09:00"
  final String reason;

  final String status; // scheduled/confirmed/completed/canceled/no_show
  final String? diagnosis;
  final String? prescription;
  final String? notes;

  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AppointmentModel({
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.reason,
    required this.status,
    this.diagnosis,
    this.prescription,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'patientId': patientId,
        'doctorId': doctorId,
        'appointmentDate': appointmentDate,
        'appointmentTime': appointmentTime,
        'reason': reason,
        'status': status,
        'diagnosis': diagnosis,
        'prescription': prescription,
        'notes': notes,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  static AppointmentModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return AppointmentModel(
      appointmentId: doc.id,
      patientId: (d['patientId'] ?? '').toString(),
      doctorId: (d['doctorId'] ?? '').toString(),
      appointmentDate: d['appointmentDate'] as Timestamp,
      appointmentTime: (d['appointmentTime'] ?? '').toString(),
      reason: (d['reason'] ?? '').toString(),
      status: (d['status'] ?? 'scheduled').toString(),
      diagnosis: d['diagnosis']?.toString(),
      prescription: d['prescription']?.toString(),
      notes: d['notes']?.toString(),
      createdAt: d['createdAt'] is Timestamp ? d['createdAt'] as Timestamp : null,
      updatedAt: d['updatedAt'] is Timestamp ? d['updatedAt'] as Timestamp : null,
    );
  }
}
