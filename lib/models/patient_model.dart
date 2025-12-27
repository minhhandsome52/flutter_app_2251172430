import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String patientId;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String dateOfBirth;
  final String gender; // male/female/other
  final String address;
  final String bloodType; // A+, O+...
  final List<String> allergies;
  final String? emergencyContact;
  final Timestamp? createdAt;

  PatientModel({
    required this.patientId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.bloodType,
    required this.allergies,
    this.emergencyContact,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'address': address,
        'bloodType': bloodType,
        'allergies': allergies,
        'emergencyContact': emergencyContact,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };

  static PatientModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return PatientModel(
      patientId: doc.id,
      email: (d['email'] ?? '').toString(),
      fullName: (d['fullName'] ?? '').toString(),
      phoneNumber: (d['phoneNumber'] ?? '').toString(),
      dateOfBirth: (d['dateOfBirth'] ?? '').toString(),
      gender: (d['gender'] ?? 'other').toString(),
      address: (d['address'] ?? '').toString(),
      bloodType: (d['bloodType'] ?? '').toString(),
      allergies: (d['allergies'] is List) ? List<String>.from(d['allergies']) : <String>[],
      emergencyContact: d['emergencyContact']?.toString(),
      createdAt: d['createdAt'] is Timestamp ? d['createdAt'] as Timestamp : null,
    );
  }
}
