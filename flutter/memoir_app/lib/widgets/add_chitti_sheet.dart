import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/chitti_models.dart';
import '../providers/chitti_provider.dart';
import '../services/api_service.dart';
import '../services/ocr_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'package:provider/provider.dart';

// ── Add Group Sheet ──────────────────────────────────────────────────────────

class AddChittiGroupSheet extends StatefulWidget {
  final Future<void> Function() onSaved;
  const AddChittiGroupSheet({super.key, required this.onSaved});

  @override
  State<AddChittiGroupSheet> createState() => _AddChittiGroupSheetState();
}

class _AddChittiGroupSheetState extends State<AddChittiGroupSheet> {
  final _nameCtrl = TextEditingController();
  final _membersCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 365));
  String _myRole = 'Member';
  bool _saving = false;

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _amountCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await context.read<ChittiProvider>().createGroup({
        'name': _nameCtrl.text.trim(),
        'totalMembers': int.tryParse(_membersCtrl.text) ?? 1,
        'monthlyAmount': double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0,
        'startDate': _startDate.toIso8601String(),
        'endDate': _endDate.toIso8601String(),
        'myRole': _myRole,
      });
      if (mounted) {
        await widget.onSaved();
        if (mounted) Navigator.pop(context);
      }
    } catch (e, st) {
      debugPrint('Chitti save error: $e\n$st');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn\'t create group. Please try again.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _membersCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'New Chitti Group',
      accentColor: AppColors.chittiAccent,
      saving: _saving,
      onSave: _save,
      children: [
        TextFormField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Group name',
            prefixIcon: Icon(Icons.group_rounded),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _membersCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total members',
                  prefixIcon: Icon(Icons.people_rounded),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monthly (₹)',
                  prefixText: '₹ ',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _DateRow(
          label: 'Start date',
          date: _startDate,
          onPick: (d) => setState(() => _startDate = d),
        ),
        const SizedBox(height: 10),
        _DateRow(
          label: 'End date',
          date: _endDate,
          onPick: (d) => setState(() => _endDate = d),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _myRole,
          decoration: const InputDecoration(labelText: 'My role'),
          items: const [
            DropdownMenuItem(value: 'Member', child: Text('Member')),
            DropdownMenuItem(value: 'Organizer', child: Text('Organizer')),
          ],
          onChanged: (v) => setState(() => _myRole = v!),
        ),
      ],
    );
  }
}

// ── Add Member Sheet ─────────────────────────────────────────────────────────

class AddChittiMemberSheet extends StatefulWidget {
  final String groupId;
  final VoidCallback onSaved;
  const AddChittiMemberSheet({super.key, required this.groupId, required this.onSaved});

  @override
  State<AddChittiMemberSheet> createState() => _AddChittiMemberSheetState();
}

class _AddChittiMemberSheetState extends State<AddChittiMemberSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _auctionCtrl = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ApiService().addChittiMember(widget.groupId, {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'auctionMonth': _auctionCtrl.text.isNotEmpty
            ? int.tryParse(_auctionCtrl.text)
            : null,
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _auctionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Add Member',
      accentColor: AppColors.chittiAccent,
      saving: _saving,
      onSave: _save,
      children: [
        TextFormField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Member name',
            prefixIcon: Icon(Icons.person_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone number',
            prefixIcon: Icon(Icons.phone_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _auctionCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Auction month (optional)',
            hintText: 'Month they received the pot',
            prefixIcon: Icon(Icons.emoji_events_rounded),
          ),
        ),
      ],
    );
  }
}

// ── Add Payment Sheet ────────────────────────────────────────────────────────

class AddChittiPaymentSheet extends StatefulWidget {
  final String groupId;
  final List<ChittiMember> members;
  final VoidCallback onSaved;

  const AddChittiPaymentSheet({
    super.key,
    required this.groupId,
    required this.members,
    required this.onSaved,
  });

  @override
  State<AddChittiPaymentSheet> createState() => _AddChittiPaymentSheetState();
}

class _AddChittiPaymentSheetState extends State<AddChittiPaymentSheet> {
  final _amountCtrl = TextEditingController();
  final _monthCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _selectedMemberId;
  String _memberName = '';
  DateTime _paidOn = DateTime.now();
  bool _saving = false;
  bool _scanning = false;

  Future<void> _scanSlip() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text('Take a photo', style: GoogleFonts.hind(fontSize: 17)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text('Choose from gallery', style: GoogleFonts.hind(fontSize: 17)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final file = await picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;

    setState(() => _scanning = true);
    try {
      final result = await OcrService.instance.analyzeChittiSlip(File(file.path));
      if (result.amount != null) _amountCtrl.text = result.amount!.toStringAsFixed(0);
      if (result.description != null && _memberName.isEmpty) {
        setState(() => _memberName = result.description!);
      }
      if (result.date != null) setState(() => _paidOn = result.date!);
    } catch (_) {}
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _save() async {
    if (_amountCtrl.text.isEmpty) return;
    final name = _memberName.isNotEmpty
        ? _memberName
        : (widget.members.where((m) => m.id == _selectedMemberId).firstOrNull?.name ?? 'Unknown');

    setState(() => _saving = true);
    try {
      await ApiService().addChittiPayment(widget.groupId, {
        'memberId': _selectedMemberId,
        'memberName': name,
        'month': int.tryParse(_monthCtrl.text) ?? 1,
        'amountPaid': double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0,
        'paidOn': _paidOn.toIso8601String(),
        'notes': _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _monthCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Sheet(
      title: 'Record Payment',
      accentColor: AppColors.chittiAccent,
      saving: _saving,
      onSave: _save,
      trailing: _scanning
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppColors.chittiAccent,
                strokeWidth: 2,
              ),
            )
          : IconButton(
              icon: const Icon(Icons.document_scanner_rounded,
                  color: AppColors.chittiAccent, size: 26),
              tooltip: 'Scan chitti slip',
              onPressed: _scanSlip,
            ),
      children: [
        if (widget.members.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            value: _selectedMemberId,
            decoration: const InputDecoration(
              labelText: 'Member (optional)',
              prefixIcon: Icon(Icons.person_rounded),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Select member...')),
              ...widget.members.map((m) =>
                  DropdownMenuItem(value: m.id, child: Text(m.name))),
            ],
            onChanged: (v) => setState(() {
              _selectedMemberId = v;
              if (v != null) {
                _memberName =
                    widget.members.firstWhere((m) => m.id == v).name;
              }
            }),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount paid',
                  prefixText: '₹ ',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _monthCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Month #'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _DateRow(
          label: 'Paid on',
          date: _paidOn,
          onPick: (d) => setState(() => _paidOn = d),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _notesCtrl,
          decoration: const InputDecoration(
            labelText: 'Notes (optional)',
            prefixIcon: Icon(Icons.notes_rounded),
          ),
        ),
      ],
    );
  }
}

// ── Shared sheet wrapper ─────────────────────────────────────────────────────

class _Sheet extends StatelessWidget {
  final String title;
  final Color accentColor;
  final bool saving;
  final Future<void> Function() onSave;
  final List<Widget> children;
  final Widget? trailing;

  const _Sheet({
    required this.title,
    required this.accentColor,
    required this.saving,
    required this.onSave,
    required this.children,
    this.trailing,
  });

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
                Text(title, style: GoogleFonts.yesevaOne(fontSize: 22)),
                const Spacer(),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 20),
            ...children,
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: saving ? null : onSave,
              style: ElevatedButton.styleFrom(backgroundColor: accentColor),
              child: saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onPick;
  const _DateRow({required this.label, required this.date, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_rounded),
        ),
        child: Text(IndianFormatter.date(date), style: GoogleFonts.hind(fontSize: 16)),
      ),
    );
  }
}
