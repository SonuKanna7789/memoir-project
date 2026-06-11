import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/voice_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class AddMemorySheet extends StatefulWidget {
  final VoidCallback onSaved;
  final bool startWithVoice;

  const AddMemorySheet({
    super.key,
    required this.onSaved,
    this.startWithVoice = false,
  });

  @override
  State<AddMemorySheet> createState() => _AddMemorySheetState();
}

class _AddMemorySheetState extends State<AddMemorySheet> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  MemoryType _type = MemoryType.PersonalMemory;
  Mood _mood = Mood.Happy;
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _listening = false;
  bool _voiceAvailable = false;

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    final available = await VoiceService.instance.initialize();
    if (mounted) setState(() => _voiceAvailable = available);
    if (available && widget.startWithVoice) {
      await Future.delayed(const Duration(milliseconds: 400));
      _startListening();
    }
  }

  Future<void> _startListening() async {
    setState(() => _listening = true);
    await VoiceService.instance.startListening(
      onResult: (text, {required isFinal}) {
        if (mounted) {
          setState(() => _contentCtrl.text = text);
          if (isFinal) setState(() => _listening = false);
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await VoiceService.instance.stopListening();
    setState(() => _listening = false);
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a title and content.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService().createMemory({
        'type': _type.name,
        'title': _titleCtrl.text.trim(),
        'content': _contentCtrl.text.trim(),
        'mood': _mood.name,
        'date': _date.toIso8601String(),
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e, st) {
      debugPrint('Memory save error: $e\n$st');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn\'t save memory. Please try again.')),
        );
      }
    }
  }

  @override
  void dispose() {
    VoiceService.instance.cancel();
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Text(
                  'New Memory',
                  style: GoogleFonts.yesevaOne(
                    fontSize: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_voiceAvailable)
                  _MicButton(
                    listening: _listening,
                    onTap: _listening ? _stopListening : _startListening,
                  ),
              ],
            ),

            if (_listening) ...[
              const SizedBox(height: 12),
              _ListeningIndicator(),
            ],

            const SizedBox(height: 20),

            DropdownButtonFormField<MemoryType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: MemoryType.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _contentCtrl,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Your memory',
                hintText: _voiceAvailable
                    ? 'Write here or tap the mic to speak...'
                    : 'Write your memory...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'How are you feeling?',
              style: GoogleFonts.hind(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Mood.values.map((m) {
                final selected = _mood == m;
                return GestureDetector(
                  onTap: () => setState(() => _mood = m),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryLight : AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${MoodEmojis.getEmoji(m.name)} ${m.name}',
                      style: GoogleFonts.hind(
                        fontSize: 14,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Date picker
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today_rounded),
                ),
                child: Text(
                  IndianFormatter.date(_date),
                  style: GoogleFonts.hind(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text('Save Memory'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  final bool listening;
  final VoidCallback onTap;
  const _MicButton({required this.listening, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: listening ? AppColors.primary : AppColors.primaryLight,
          shape: BoxShape.circle,
          boxShadow: listening
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                  )
                ]
              : null,
        ),
        child: Icon(
          listening ? Icons.stop_rounded : Icons.mic_rounded,
          color: listening ? Colors.white : AppColors.primary,
          size: 26,
        ),
      ),
    );
  }
}

class _ListeningIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.graphic_eq_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Text(
            'Listening... tap mic to stop',
            style: GoogleFonts.hind(
              fontSize: 14,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
