import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class WhatsAppChatScreen extends StatefulWidget {
  final PatientUser user;
  final DoctorModel doctor;

  const WhatsAppChatScreen({
    super.key,
    required this.user,
    required this.doctor,
  });

  @override
  State<WhatsAppChatScreen> createState() => _WhatsAppChatScreenState();
}

class _WhatsAppChatScreenState extends State<WhatsAppChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isTyping = false;
  String _currentState = 'language_select';
  late String _patientName;

  @override
  void initState() {
    super.initState();
    _patientName = widget.user.name;
    _startFreshChat();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatNowTime() {
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final min = now.minute.toString().padLeft(2, '0');
    final period = now.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$min $period';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<ChatOption> _extractInteractiveButtons(String msgText, String state) {
    if (msgText.isEmpty) return [];

    // 1. Language Selection
    if (msgText.contains('Choose your language') ||
        msgText.contains('भाषा चुनें') ||
        msgText.contains('भाषा निवडा') ||
        msgText.contains('Welcome to') ||
        state == 'greeting' ||
        state == 'language_select') {
      return const [
        ChatOption(text: '1', label: '🇬🇧 1. English', variant: OptionVariant.primary),
        ChatOption(text: '2', label: '🇮🇳 2. हिंदी (Hindi)'),
        ChatOption(text: '3', label: '🚩 3. मराठी (Marathi)'),
      ];
    }

    // 2. Main Menu
    if (msgText.contains('How can I help you?') ||
        msgText.contains('Language set to') ||
        msgText.contains('भाषा हिंदी में सेट की गई') ||
        msgText.contains('भाषा मराठी मध्ये सेट केली') ||
        msgText.contains('1️⃣ Book appointment') ||
        msgText.contains('1️⃣ अपॉइंटमेंट बुक करें') ||
        msgText.contains('1️⃣ अपॉइंटमेंट बुक करा') ||
        state == 'main_menu') {
      return const [
        ChatOption(text: '1', label: '📅 1. Book Appointment', variant: OptionVariant.primary),
        ChatOption(text: '2', label: '⏰ 2. Check Available Slots'),
        ChatOption(text: '3', label: '📋 3. My Appointments'),
        ChatOption(text: '4', label: '❌ 4. Cancel Appointment'),
        ChatOption(text: '5', label: '🔄 5. Reschedule Appointment'),
        ChatOption(text: '6', label: '🏥 6. Clinic Hours & Info'),
        ChatOption(text: '7', label: '👨‍⚕️ 7. Talk to Receptionist'),
      ];
    }

    // 3. Ask Name
    if (msgText.contains('Please enter your full name') ||
        msgText.contains('अपना पूरा नाम दर्ज करें') ||
        msgText.contains('तुमचे पूर्ण नाव प्रविष्ट करा') ||
        state == 'ask_name') {
      return [
        ChatOption(
          text: _patientName,
          label: '👤 Send My Name: "$_patientName"',
          variant: OptionVariant.primary,
        ),
      ];
    }

    // 4. Ask Date
    if (msgText.contains('appointment date (DD/MM/YYYY)') ||
        msgText.contains('तारीख दर्ज करें') ||
        msgText.contains('तारीख प्रविष्ट करा') ||
        msgText.contains('Invalid date format') ||
        state == 'ask_date' ||
        state == 'ask_new_date') {
      String fmt(DateTime d) =>
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
      final now = DateTime.now();
      final today = fmt(now);
      final tomorrow = fmt(now.add(const Duration(days: 1)));
      final dayAfter = fmt(now.add(const Duration(days: 2)));
      return [
        ChatOption(text: today, label: '📅 Today ($today)'),
        ChatOption(text: tomorrow, label: '📅 Tomorrow ($tomorrow)', variant: OptionVariant.primary),
        ChatOption(text: dayAfter, label: '📅 Day After ($dayAfter)'),
      ];
    }

    // 5. Select Slot
    if (msgText.contains('Available slots for') ||
        msgText.contains('उपलब्ध स्लॉट') ||
        msgText.contains('Type the slot number') ||
        state == 'select_slot' ||
        state == 'select_new_slot') {
      final regex = RegExp(r'(\d+)\.\s*([0-9:AMPMapm\s-]+)');
      final matches = regex.allMatches(msgText);
      final slotButtons = <ChatOption>[];
      for (final m in matches) {
        final numStr = m.group(1) ?? '';
        final timeStr = (m.group(2) ?? '').trim();
        if (numStr.isNotEmpty) {
          slotButtons.add(ChatOption(text: numStr, label: '⏰ $numStr. $timeStr'));
        }
      }
      if (slotButtons.isNotEmpty) return slotButtons;
    }

    // 6. Confirm Booking
    if (msgText.contains('confirm your booking') ||
        msgText.contains('पुष्टि करें') ||
        msgText.contains('पुष्टी करा') ||
        msgText.contains("'yes' to confirm") ||
        state == 'confirm_booking') {
      return const [
        ChatOption(text: 'yes', label: '✅ Yes, Confirm Booking', variant: OptionVariant.success),
        ChatOption(text: 'no', label: '❌ No, Cancel & Restart', variant: OptionVariant.danger),
      ];
    }

    // 7. Booking Confirmed
    if (msgText.contains('Appointment confirmed!') || msgText.contains('अपॉइंटमेंट पुष्टि')) {
      return const [
        ChatOption(text: 'menu', label: '📋 Main Menu'),
        ChatOption(text: '3', label: '📋 View My Appointments'),
        ChatOption(text: '6', label: '📍 Clinic Address & Directions'),
      ];
    }

    // 8. My Appointments
    if (msgText.contains('Your appointments:') ||
        msgText.contains('आपकी अपॉइंटमेंट:') ||
        msgText.contains('तुमच्या अपॉइंटमेंट:')) {
      final idMatch = RegExp(r'ID:\s*([a-zA-Z0-9_-]{8,})').firstMatch(msgText);
      final apptId = idMatch?.group(1);
      return [
        if (apptId != null)
          ChatOption(
            text: apptId,
            label: '📋 Copy/Send ID #${apptId.substring(0, 8)}',
            variant: OptionVariant.primary,
          ),
        const ChatOption(text: '4', label: '❌ Cancel Appointment', variant: OptionVariant.danger),
        const ChatOption(text: '5', label: '🔄 Reschedule Appointment'),
        const ChatOption(text: 'menu', label: '↩️ Main Menu'),
      ];
    }

    // 9. Generic Back to Menu
    if (msgText.contains("Type 'menu'") ||
        msgText.contains("'menu' टाइप करें") ||
        msgText.contains("'menu' टाइप करा")) {
      return const [
        ChatOption(text: 'menu', label: '↩️ Main Menu'),
        ChatOption(text: '1', label: '📅 Book Appointment'),
      ];
    }

    return const [];
  }

  Future<void> _startFreshChat() async {
    setState(() {
      _isTyping = true;
      _messages.clear();
    });

    try {
      final res = await ApiService.simulateWhatsApp(
        phone: widget.user.phone,
        message: 'reset',
        doctorId: widget.doctor.id,
      );
      if (!mounted) return;
      final replyText = (res['bot_reply'] ?? '').toString();
      final initialState = (res['conversation_state'] ?? 'language_select').toString();

      setState(() {
        _isTyping = false;
        _currentState = initialState;
        _messages.add(
          ChatMessage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            isDoctor: true,
            senderName: '${widget.doctor.name} (Clinic)',
            text: replyText,
            state: initialState,
            options: _extractInteractiveButtons(replyText, initialState),
            time: _formatNowTime(),
          ),
        );
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      final fallback =
          '👋 Welcome to ${widget.doctor.clinicName}!\n\nChoose your language / भाषा चुनें / भाषा निवडा:\n1️⃣ English\n2️⃣ हिंदी\n3️⃣ मराठी\n\nType 1, 2, or 3';
      setState(() {
        _isTyping = false;
        _currentState = 'language_select';
        _messages.add(
          ChatMessage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            isDoctor: true,
            senderName: '${widget.doctor.name} (Clinic)',
            text: fallback,
            state: 'language_select',
            options: _extractInteractiveButtons(fallback, 'language_select'),
            time: _formatNowTime(),
          ),
        );
      });
    }
  }

  Future<void> _handleSend([String? presetText]) async {
    final textToSend = (presetText ?? _inputController.text).trim();
    if (textToSend.isEmpty) return;

    if (presetText == null) {
      _inputController.clear();
    }

    setState(() {
      _messages.add(
        ChatMessage(
          id: '${DateTime.now().millisecondsSinceEpoch}_u',
          isDoctor: false,
          senderName: _patientName,
          text: textToSend,
          state: _currentState,
          time: _formatNowTime(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final res = await ApiService.simulateWhatsApp(
        phone: widget.user.phone,
        message: textToSend,
        doctorId: widget.doctor.id,
      );
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;

      final replyText = (res['bot_reply'] ?? 'Message received.').toString();
      final newState = (res['conversation_state'] ?? 'main_menu').toString();

      if (_currentState == 'ask_name' && textToSend.length > 2) {
        _patientName = textToSend;
      }

      setState(() {
        _isTyping = false;
        _currentState = newState;
        _messages.add(
          ChatMessage(
            id: '${DateTime.now().millisecondsSinceEpoch}_b',
            isDoctor: true,
            senderName: '${widget.doctor.name} (Clinic)',
            text: replyText,
            state: newState,
            options: _extractInteractiveButtons(replyText, newState),
            time: _formatNowTime(),
          ),
        );
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            id: '${DateTime.now().millisecondsSinceEpoch}_err',
            isDoctor: true,
            senderName: 'System',
            text: '⚠️ Unable to reach backend server. Ensure FastAPI is running on port 8000.',
            state: _currentState,
            time: _formatNowTime(),
          ),
        );
      });
      _scrollToBottom();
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
    final isWide = MediaQuery.of(context).size.width >= 860;

    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      body: SafeArea(
        child: isWide
            ? Row(
                children: [
                  SizedBox(width: 320, child: _buildLeftSidebar()),
                  Expanded(child: _buildChatPanel(showBack: false)),
                ],
              )
            : _buildChatPanel(showBack: true),
      ),
    );
  }

  Widget _buildLeftSidebar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111B21),
        border: Border(right: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Column(
        children: [
          // User Profile Bar
          Container(
            height: 64,
            color: const Color(0xFF202C33),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF6366F1)]),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _patientName.isNotEmpty ? _patientName[0].toUpperCase() : 'P',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _patientName,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFE9EDEF)),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.user.phone,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF8696A0)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Switch Doctor',
                  icon: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF06B6D4)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                IconButton(
                  tooltip: 'Logout',
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFFDA4AF), size: 20),
                  onPressed: _logout,
                ),
              ],
            ),
          ),

          // Active Doctor Tile
          Container(
            color: const Color(0xFF2A3942),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF10B981)]),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                  ),
                  child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.doctor.clinicName,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFFE9EDEF)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Text(
                            'Active',
                            style: TextStyle(fontSize: 11, color: Color(0xFF25D366), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${widget.doctor.name} (${widget.doctor.specialization})',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF8696A0)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Clinic Summary Card
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF182229),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.business_rounded, size: 15, color: Color(0xFF06B6D4)),
                    SizedBox(width: 6),
                    Text(
                      'Clinic Information',
                      style: TextStyle(color: Color(0xFFE9EDEF), fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('📍 Address: ${widget.doctor.clinicAddress}',
                    style: const TextStyle(color: Color(0xFF8696A0), fontSize: 12, height: 1.5)),
                Text('🕒 Slot Duration: ${widget.doctor.consultationDurationMin} mins (Mon–Sat)',
                    style: const TextStyle(color: Color(0xFF8696A0), fontSize: 12, height: 1.5)),
                Text('📞 Helpline: ${widget.doctor.clinicPhone}',
                    style: const TextStyle(color: Color(0xFF8696A0), fontSize: 12, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatPanel({required bool showBack}) {
    return Column(
      children: [
        // Top WhatsApp Header
        Container(
          height: 64,
          color: const Color(0xFF202C33),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'Change Doctor',
                  icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFFE9EDEF)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF10B981)]),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                ),
                child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${widget.doctor.name} (${widget.doctor.clinicName})',
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFFE9EDEF)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 15,
                          height: 15,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF00A884)),
                          child: const Icon(Icons.check, size: 10, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Row(
                      children: [
                        CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF25D366)),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'online • Official Automated WhatsApp Assistant',
                            style: TextStyle(fontSize: 11, color: Color(0xFF8696A0)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _startFreshChat,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  foregroundColor: const Color(0xFFE9EDEF),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.restart_alt_rounded, size: 16, color: Color(0xFF06B6D4)),
                label: const Text('Restart', style: TextStyle(fontSize: 12)),
              ),
              if (showBack)
                IconButton(
                  tooltip: 'Logout',
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFFFDA4AF), size: 20),
                  onPressed: _logout,
                ),
            ],
          ),
        ),

        // Chat Stream
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF182229),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'TODAY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF8696A0)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF182229),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '🔒 Messages are synced with SmartDoctor Clinic. Tap options below or type to book your appointment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Color(0xFFFEDB78), height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              ..._messages.map((msg) => _MessageBubble(
                    message: msg,
                    onTapOption: (val) => _handleSend(val),
                  )),

              if (_isTyping)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF202C33),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                        bottomRight: Radius.circular(14),
                      ),
                    ),
                    child: Text(
                      '${widget.doctor.name} is typing...',
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF8696A0), fontStyle: FontStyle.italic),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Bottom Input Bar
        Container(
          color: const Color(0xFF202C33),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  onSubmitted: (_) => _handleSend(),
                  style: const TextStyle(color: Color(0xFFE9EDEF), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: _currentState == 'ask_name'
                        ? "Type patient's full name (or tap button above)..."
                        : 'Type a message or tap options above...',
                    hintStyle: const TextStyle(color: Color(0xFF8696A0), fontSize: 13.5),
                    filled: true,
                    fillColor: const Color(0xFF2A3942),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => _handleSend(),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF00A884),
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ValueChanged<String> onTapOption;

  const _MessageBubble({required this.message, required this.onTapOption});

  @override
  Widget build(BuildContext context) {
    final isDoctor = message.isDoctor;
    final isConfirmed = message.text.contains('Appointment confirmed') ||
        message.text.contains('अपॉइंटमेंट पुष्टि') ||
        message.text.contains('अपॉइंटमेंट पुष्टी');

    return Align(
      alignment: isDoctor ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: isDoctor ? const Color(0xFF202C33) : const Color(0xFF005C4B),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isDoctor ? 2 : 16),
            topRight: Radius.circular(isDoctor ? 16 : 2),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDoctor)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.senderName,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF25D366)),
                    ),
                    const SizedBox(width: 6),
                    const Text('Verified', style: TextStyle(fontSize: 10, color: Color(0xFF8696A0))),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'You (${message.senderName})',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF53BDEB)),
                ),
              ),

            Text(
              message.text,
              style: TextStyle(
                fontSize: 13.8,
                height: 1.45,
                color: isConfirmed ? const Color(0xFF34D399) : const Color(0xFFE9EDEF),
                fontWeight: isConfirmed ? FontWeight.w600 : FontWeight.normal,
              ),
            ),

            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isDoctor ? const Color(0xFF8696A0) : const Color(0xFF85C7B7),
                  ),
                ),
                if (!isDoctor) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF53BDEB)),
                ],
              ],
            ),

            if (message.options.isNotEmpty) ...[
              const SizedBox(height: 10),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),
              const SizedBox(height: 10),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 12, color: Color(0xFF22D3EE)),
                  SizedBox(width: 5),
                  Text(
                    'TAP OPTION TO SEND:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: Color(0xFF22D3EE),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.options.map((opt) {
                  Color bg;
                  Color border;
                  switch (opt.variant) {
                    case OptionVariant.success:
                      bg = const Color(0xFF10B981).withValues(alpha: 0.35);
                      border = const Color(0xFF10B981);
                    case OptionVariant.danger:
                      bg = const Color(0xFFF43F5E).withValues(alpha: 0.35);
                      border = const Color(0xFFF43F5E);
                    case OptionVariant.primary:
                      bg = const Color(0xFF06B6D4).withValues(alpha: 0.30);
                      border = const Color(0xFF06B6D4);
                    case OptionVariant.normal:
                      bg = const Color(0xFF2A3942);
                      border = Colors.white.withValues(alpha: 0.16);
                  }
                  return InkWell(
                    onTap: () => onTapOption(opt.text),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            opt.label,
                            style: const TextStyle(color: Colors.white, fontSize: 12.8, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.chevron_right_rounded, size: 15, color: Color(0xFF22D3EE)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
