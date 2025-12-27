import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String doctorId;
  final String email;
  final String fullName;
  final String phoneNumber;

  final String specialization;
  final String qualification;
  final int experience;
  final double consultationFee;
  final double rating;

  final List<String> availableDays; // ["Monday"...]
  final List<String> availableTimeSlots; // ["09:00","10:00","14:00"]
  final Timestamp? createdAt;

  DoctorModel({
    required this.doctorId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.specialization,
    required this.qualification,
    required this.experience,
    required this.consultationFee,
    required this.rating,
    required this.availableDays,
    required this.availableTimeSlots,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'specialization': specialization,
        'qualification': qualification,
        'experience': experience,
        'consultationFee': consultationFee,
        'rating': rating,
        'availableDays': availableDays,
        'availableTimeSlots': availableTimeSlots,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };

  static DoctorModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return DoctorModel(
      doctorId: doc.id,
      email: (d['email'] ?? '').toString(),
      fullName: (d['fullName'] ?? '').toString(),
      phoneNumber: (d['phoneNumber'] ?? '').toString(),
      specialization: (d['specialization'] ?? 'General').toString(),
      qualification: (d['qualification'] ?? '').toString(),
      experience: (d['experience'] is num) ? (d['experience'] as num).toInt() : 0,
      consultationFee: (d['consultationFee'] is num) ? (d['consultationFee'] as num).toDouble() : 0,
      rating: (d['rating'] is num) ? (d['rating'] as num).toDouble() : 0,
      availableDays: (d['availableDays'] is List) ? List<String>.from(d['availableDays']) : <String>[],
      availableTimeSlots: (d['availableTimeSlots'] is List) ? List<String>.from(d['availableTimeSlots']) : <String>[],
      createdAt: d['createdAt'] is Timestamp ? d['createdAt'] as Timestamp : null,
    );
  }
}
