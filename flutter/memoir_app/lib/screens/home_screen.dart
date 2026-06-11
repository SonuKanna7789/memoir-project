import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/add_memory_sheet.dart';
import 'auth_screen.dart';
import 'timeline_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  DashboardSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final summary = await _api.getDashboard();
      if (mounted) setState(() { _summary = summary; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openVoiceMemory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddMemorySheet(onSaved: _load, startWithVoice: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firstName = (auth.userName ?? 'Friend').split(' ').first;
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: GoogleFonts.yesevaOne(fontSize: 24, color: AppColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.timeline_rounded),
            tooltip: 'Timeline',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TimelineScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                'Namaste, $firstName 🙏',
                style: GoogleFonts.yesevaOne(
                  fontSize: 28,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                IndianFormatter.longDate(now),
                style: GoogleFonts.hind(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Medicine alert (high visibility when medicines are due)
              if (_summary != null && _summary!.medicineAlerts.isNotEmpty) ...[
                _MedicineAlertCard(alerts: _summary!.medicineAlerts),
                const SizedBox(height: 20),
              ],

              // "What happened today?" voice prompt card
              _TodayPromptCard(onTap: _openVoiceMemory),
              const SizedBox(height: 24),

              // 4 large section cards
              Text(
                'My Sections',
                style: GoogleFonts.hind(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: const [
                  _SectionCard(
                    icon: Icons.auto_stories_rounded,
                    label: 'Diary',
                    subtitle: 'Memories & stories',
                    accent: AppColors.memoryAccent,
                    bg: AppColors.memoryBg,
                    tabIndex: 1,
                  ),
                  _SectionCard(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Money',
                    subtitle: 'Finance & chitti',
                    accent: AppColors.financeAccent,
                    bg: AppColors.financeBg,
                    tabIndex: 2,
                  ),
                  _SectionCard(
                    icon: Icons.favorite_rounded,
                    label: 'Health',
                    subtitle: 'Medicines & contacts',
                    accent: AppColors.healthAccent,
                    bg: AppColors.healthBg,
                    tabIndex: 3,
                  ),
                  _SectionCard(
                    icon: Icons.lock_rounded,
                    label: 'Safe',
                    subtitle: 'Passwords',
                    accent: AppColors.vaultAccent,
                    bg: AppColors.vaultBg,
                    tabIndex: 4,
                  ),
                ],
              ),

              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),

              // Latest memory preview
              if (!_loading && _summary?.latestMemory != null) ...[
                const SizedBox(height: 24),
                Text(
                  'Latest Memory',
                  style: GoogleFonts.hind(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _LatestMemoryCard(memory: _summary!.latestMemory!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineAlertCard extends StatelessWidget {
  final List<Medicine> alerts;
  const _MedicineAlertCard({required this.alerts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warning, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💊', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                'Medicine Reminders',
                style: GoogleFonts.hind(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...alerts.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${m.name} — ${m.dosage}',
                    style: GoogleFonts.hind(fontSize: 16),
                  ),
                ),
                Text(
                  m.time,
                  style: GoogleFonts.hind(
                    fontWeight: FontWeight.w600,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _TodayPromptCard extends StatelessWidget {
  final VoidCallback onTap;
  const _TodayPromptCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What happened today?',
                    style: GoogleFonts.yesevaOne(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to speak your memory',
                    style: GoogleFonts.hind(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accent;
  final Color bg;
  final int tabIndex;

  const _SectionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.bg,
    required this.tabIndex,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Switch to the corresponding bottom nav tab via a callback or a shared state
        // For now, navigate isn't wired here — tapping home cards is cosmetic
        // The real navigation is via the bottom nav tabs
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 36, color: accent),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.hind(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.hind(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestMemoryCard extends StatelessWidget {
  final MemoryItem memory;
  const _LatestMemoryCard({required this.memory});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.memoryBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.memoryAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                MoodEmojis.getEmoji(memory.mood.name),
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  memory.title,
                  style: GoogleFonts.hind(
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            memory.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.hind(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            IndianFormatter.date(memory.date),
            style: GoogleFonts.hind(
              fontSize: 13,
              color: AppColors.memoryAccent,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
