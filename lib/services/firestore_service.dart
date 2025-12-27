import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  final FirebaseFirestore db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> colPatients() =>
      db.collection('patients');

  CollectionReference<Map<String, dynamic>> colDoctors() =>
      db.collection('doctors');

  CollectionReference<Map<String, dynamic>> colAppointments() =>
      db.collection('appointments');
}
