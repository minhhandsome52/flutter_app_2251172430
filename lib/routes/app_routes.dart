import 'package:flutter/material.dart';

import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/debug/seed_screen.dart';
import '../screens/doctors/doctors_list_screen.dart';
import '../screens/doctors/doctor_detail_screen.dart';
import '../screens/appointments/create_appointment_screen.dart';
import '../screens/appointments/appointments_list_screen.dart';
import '../screens/appointments/appointment_detail_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  static const seed = '/seed';

  static const doctors = '/doctors';
  static const doctorDetail = '/doctor-detail';

  static const createAppointment = '/create-appointment';
  static const appointments = '/appointments';
  static const appointmentDetail = '/appointment-detail';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        seed: (_) => const SeedScreen(),
        doctors: (_) => const DoctorsListScreen(),
        doctorDetail: (_) => const DoctorDetailScreen(),
        createAppointment: (_) => const CreateAppointmentScreen(),
        appointments: (_) => const AppointmentsListScreen(),
        appointmentDetail: (_) => const AppointmentDetailScreen(),
      };
}
