enum OptionVariant { normal, primary, success, danger }

class PatientUser {
  final String id;
  final String name;
  final String phone;
  final String language;
  final String token;

  const PatientUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.language,
    required this.token,
  });

  factory PatientUser.fromAuthJson(Map<String, dynamic> json) {
    final p = (json['patient'] as Map<String, dynamic>?) ?? {};
    return PatientUser(
      id: (p['id'] ?? '').toString(),
      name: (p['name'] ?? 'Patient').toString(),
      phone: (p['phone'] ?? '').toString(),
      language: (p['language'] ?? 'en').toString(),
      token: (json['access_token'] ?? '').toString(),
    );
  }
}

class DoctorModel {
  final String id;
  final String name;
  final String specialization;
  final String clinicName;
  final String clinicAddress;
  final String clinicPhone;
  final int consultationDurationMin;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.clinicName,
    required this.clinicAddress,
    required this.clinicPhone,
    required this.consultationDurationMin,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: (json['id'] ?? 'doc-default').toString(),
      name: (json['name'] ?? 'Dr. Sameer Kulkarni').toString(),
      specialization: (json['specialization'] ?? 'Consultant Physician').toString(),
      clinicName: (json['clinic_name'] ?? 'SmartDoctor Clinic').toString(),
      clinicAddress: (json['clinic_address'] ?? 'Pune').toString(),
      clinicPhone: (json['clinic_phone'] ?? '+91 98765 43210').toString(),
      consultationDurationMin: (json['consultation_duration_min'] as num?)?.toInt() ?? 30,
    );
  }
}

class ChatOption {
  final String text;
  final String label;
  final OptionVariant variant;

  const ChatOption({
    required this.text,
    required this.label,
    this.variant = OptionVariant.normal,
  });
}

class ChatMessage {
  final String id;
  final bool isDoctor;
  final String senderName;
  final String text;
  final String state;
  final List<ChatOption> options;
  final String time;

  const ChatMessage({
    required this.id,
    required this.isDoctor,
    required this.senderName,
    required this.text,
    required this.state,
    this.options = const [],
    required this.time,
  });
}
