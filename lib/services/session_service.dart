import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  SessionService._();
  static final instance = SessionService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? get patientId => _prefs.getString('patientId');

  Future<void> setPatientId(String id) => _prefs.setString('patientId', id);

  Future<void> clear() async {
    await _prefs.remove('patientId');
  }
}
