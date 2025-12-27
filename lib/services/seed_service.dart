import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';

class SeedService {
  SeedService._();
  static final instance = SeedService._();

  final _db = FirestoreService.instance.db;

  Future<void> seedAll() async {
    final metaRef = _db.collection('_meta').doc('seed_2251172430');
    final meta = await metaRef.get();
    if (meta.exists) return;

    final patientsRef = FirestoreService.instance.colPatients();
    final doctorsRef = FirestoreService.instance.colDoctors();
    final apptsRef = FirestoreService.instance.colAppointments();

    // Patients >=5
    final patientIds = <String>[];
    final patients = [
      {
        "email": "p1@gmail.com",
        "fullName": "Nguyen An",
        "phoneNumber": "0901000001",
        "dateOfBirth": "2003-01-10",
        "gender": "male",
        "address": "TP.HCM",
        "bloodType": "A+",
        "allergies": ["Seafood"],
        "emergencyContact": "0909000001",
      },
      {
        "email": "p2@gmail.com",
        "fullName": "Tran Bich",
        "phoneNumber": "0901000002",
        "dateOfBirth": "2002-05-20",
        "gender": "female",
        "address": "Ha Noi",
        "bloodType": "O+",
        "allergies": ["Dust", "Pollen"],
        "emergencyContact": null,
      },
      {
        "email": "p3@gmail.com",
        "fullName": "Le Cuong",
        "phoneNumber": "0901000003",
        "dateOfBirth": "2001-11-02",
        "gender": "male",
        "address": "Da Nang",
        "bloodType": "B+",
        "allergies": [],
        "emergencyContact": "0911000003",
      },
      {
        "email": "p4@gmail.com",
        "fullName": "Pham Duyen",
        "phoneNumber": "0901000004",
        "dateOfBirth": "2004-03-15",
        "gender": "female",
        "address": "Can Tho",
        "bloodType": "AB+",
        "allergies": ["Penicillin"],
        "emergencyContact": null,
      },
      {
        "email": "p5@gmail.com",
        "fullName": "Vo Em",
        "phoneNumber": "0901000005",
        "dateOfBirth": "2003-09-09",
        "gender": "other",
        "address": "Binh Duong",
        "bloodType": "A-",
        "allergies": ["Milk"],
        "emergencyContact": "0909000005",
      },
    ];

    for (final p in patients) {
      final doc = patientsRef.doc();
      await doc.set({...p, "createdAt": FieldValue.serverTimestamp()});
      patientIds.add(doc.id);
    }

    // Doctors >=8
    final doctorIds = <String>[];
    final specs = [
      "Cardiology",
      "Dermatology",
      "Pediatrics",
      "Orthopedics",
      "General",
      "Neurology",
      "ENT",
      "Ophthalmology",
    ];
    final days = ["Monday", "Wednesday", "Friday"];
    final slots = ["09:00", "10:00", "14:00"];

    for (int i = 0; i < 8; i++) {
      final doc = doctorsRef.doc();
      await doc.set({
        "email": "doctor${i + 1}@gmail.com",
        "fullName": "Dr. Doctor ${i + 1}",
        "phoneNumber": "09020000${(i + 1).toString().padLeft(2, '0')}",
        "specialization": specs[i],
        "qualification": "MBBS",
        "experience": 2 + i,
        "consultationFee": 200000 + (i * 50000),
        "rating": 4.2 + (i % 3) * 0.2,
        "availableDays": days,
        "availableTimeSlots": slots,
        "createdAt": FieldValue.serverTimestamp(),
      });
      doctorIds.add(doc.id);
    }

    // Appointments >=12
    final statuses = ["scheduled", "confirmed", "completed", "canceled", "no_show"];

    Timestamp dateOnly(DateTime d) {
      final only = DateTime(d.year, d.month, d.day);
      return Timestamp.fromDate(only);
    }

    for (int i = 0; i < 12; i++) {
      final pId = patientIds[i % patientIds.length];
      final dId = doctorIds[i % doctorIds.length];
      final date = DateTime.now().add(Duration(days: i % 7));
      final time = slots[i % slots.length];
      final st = statuses[i % statuses.length];

      final doc = apptsRef.doc();
      await doc.set({
        "patientId": pId,
        "doctorId": dId,
        "appointmentDate": dateOnly(date),
        "appointmentTime": time,
        "reason": "Reason #${i + 1}",
        "status": st,
        "diagnosis": st == "completed" ? "Common cold" : null,
        "prescription": st == "completed" ? "Rest + Vitamin C" : null,
        "notes": (i % 2 == 0) ? "Note ${i + 1}" : null,
        "createdAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    }

    await metaRef.set({
      "seeded": true,
      "studentId": "2251172430",
      "createdAt": FieldValue.serverTimestamp(),
      "hint_login": "Login = p1@gmail.com / 0901000001",
    });
  }
}
