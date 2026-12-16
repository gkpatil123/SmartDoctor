import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'whatsapp_chat_screen.dart';

class DoctorSelectScreen extends StatefulWidget {
  final PatientUser user;

  const DoctorSelectScreen({super.key, required this.user});

  @override
  State<DoctorSelectScreen> createState() => _DoctorSelectScreenState();
}

class _DoctorSelectScreenState extends State<DoctorSelectScreen> {
  List<DoctorModel> _doctors = [];
  String _search = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.getDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _doctors.where((d) {
      final q = _search.toLowerCase();
      return d.name.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q) ||
          d.clinicName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF202C33),
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF06B6D4), Color(0xFF6366F1)],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : 'P',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${widget.user.name}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFE9EDEF)),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.user.phone,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF8696A0)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Doctors',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFAEBAC1)),
            onPressed: _loadDoctors,
          ),
          TextButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, size: 17, color: Color(0xFFFDA4AF)),
            label: const Text('Logout', style: TextStyle(color: Color(0xFFFDA4AF))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select a Doctor to Book Appointment',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE9EDEF),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose a specialist below to start an automated WhatsApp booking chat in English, Hindi, or Marathi.',
                  style: TextStyle(fontSize: 13.5, color: Color(0xFF8696A0)),
                ),
                const SizedBox(height: 16),

                // Search bar
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(color: Color(0xFFE9EDEF), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search doctor name, specialization, or clinic...',
                    hintStyle: const TextStyle(color: Color(0xFF8696A0), fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF8696A0)),
                    filled: true,
                    fillColor: const Color(0xFF202C33),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFF00A884)))
                      : _error != null
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.cloud_off, color: Color(0xFFFDA4AF), size: 42),
                                  const SizedBox(height: 10),
                                  Text(_error!, style: const TextStyle(color: Color(0xFFFDA4AF))),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _loadDoctors,
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00A884)),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : filtered.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No matching doctors found.',
                                    style: TextStyle(color: Color(0xFF8696A0)),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final doc = filtered[index];
                                    return _DoctorCard(
                                      doctor: doc,
                                      onSelect: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => WhatsAppChatScreen(
                                              user: widget.user,
                                              doctor: doc,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onSelect;

  const _DoctorCard({required this.doctor, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF111B21),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF06B6D4), Color(0xFF10B981)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
              ),
              child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          doctor.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE9EDEF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF00A884),
                        ),
                        child: const Icon(Icons.check, size: 11, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialization,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF25D366),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _MetaChip(icon: Icons.local_hospital_outlined, text: doctor.clinicName),
                      _MetaChip(icon: Icons.location_on_outlined, text: doctor.clinicAddress),
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        text: '${doctor.consultationDurationMin} min slots • Mon–Sat',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: onSelect,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A884),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                      label: const Text(
                        'Chat on WhatsApp & Book',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF8696A0)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: Color(0xFF8696A0)),
          ),
        ),
      ],
    );
  }
}
