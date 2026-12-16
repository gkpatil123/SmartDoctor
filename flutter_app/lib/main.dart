import 'package:material_ui/material_ui.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const SmartDoctorUserApp());
}

class SmartDoctorUserApp extends StatelessWidget {
  const SmartDoctorUserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartDoctor WhatsApp Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B141A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A884),
          secondary: Color(0xFF06B6D4),
          surface: Color(0xFF111B21),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
